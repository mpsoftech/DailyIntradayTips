import 'dart:async';
import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._internal();
  NotificationService._internal();

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;
  late final FlutterLocalNotificationsPlugin _localNotifications;

  final _messageController = StreamController<RemoteMessage>.broadcast();
  Stream<RemoteMessage> get messageStream => _messageController.stream;

  final _clickController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get clickStream => _clickController.stream;

  Map<String, dynamic>? _pendingClickData;
  Map<String, dynamic>? get pendingClickData {
    final data = _pendingClickData;
    _pendingClickData = null; // Clear after reading
    return data;
  }

  Future<void> init() async {
    if (kIsWeb) return;

    _localNotifications = FlutterLocalNotificationsPlugin();

    // 1. Request Permission
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      if (kDebugMode) print('User granted notification permission');

      // 2. Subscribe to global topic
      await subscribeToTopic('global');

      // 3. Initialize Local Notifications for Foreground
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const DarwinInitializationSettings iosSettings =
          DarwinInitializationSettings();

      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _localNotifications.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          if (response.payload != null) {
            try {
              final Map<String, dynamic> data = jsonDecode(response.payload!);
              _clickController.add(data);
            } catch (e) {
              if (kDebugMode) print('Error parsing notification payload: $e');
            }
          }
        },
      );

      // 4. Listen for Foreground Messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        if (kDebugMode) {
          print('Received foreground message: ${message.notification?.title}');
        }
        _messageController.add(message);
        _showLocalNotification(message);
      });

      // Also listen for background messages when app is opened from notification
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        final Map<String, dynamic> clickData = {
          'title': message.notification?.title,
          'body': message.notification?.body,
          ...message.data,
        };
        _clickController.add(clickData);
      });

      // Handle terminated state notification click
      RemoteMessage? initialMessage =
          await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) {
        final Map<String, dynamic> clickData = {
          'title': initialMessage.notification?.title,
          'body': initialMessage.notification?.body,
          ...initialMessage.data,
        };
        _pendingClickData = clickData;
        _clickController.add(clickData);
      }
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'high_importance_channel',
      'High Importance Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    final payload = jsonEncode({
      'title': message.notification?.title,
      'body': message.notification?.body,
      ...message.data,
    });

    await _localNotifications.show(
      id: message.hashCode,
      title: message.notification?.title,
      body: message.notification?.body,
      notificationDetails: details,
      payload: payload,
    );
  }

  Future<void> subscribeToTopic(String topic) async {
    if (kIsWeb) return;
    try {
      await _messaging.subscribeToTopic(topic);
      if (kDebugMode) print('Subscribed to topic: $topic');
    } catch (e) {
      if (kDebugMode) print('Error subscribing to topic $topic: $e');
    }
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    if (kIsWeb) return;
    try {
      await _messaging.unsubscribeFromTopic(topic);
      if (kDebugMode) print('Unsubscribed from topic: $topic');
    } catch (e) {
      if (kDebugMode) print('Error unsubscribing from topic $topic: $e');
    }
  }
}
