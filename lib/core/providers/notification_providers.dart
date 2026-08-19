import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

class UnreadNiftyTipsNotifier extends StateNotifier<int> {
  StreamSubscription? _subscription;

  UnreadNiftyTipsNotifier() : super(0) {
    _loadCount();
    _subscribe();
  }

  static const _kUnreadCountKey = 'unread_nifty_tips_count';

  void _subscribe() {
    _subscription?.cancel();
    _subscription =
        NotificationService.instance.messageStream.listen((message) {
      final title = message.notification?.title ?? '';
      // Only increment for Special Tips notifications
      if (title.contains('Special Tips')) {
        increment();
      }
    });
  }

  Future<void> _loadCount() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getInt(_kUnreadCountKey) ?? 0;
  }

  Future<void> increment() async {
    state++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kUnreadCountKey, state);
  }

  Future<void> reset() async {
    state = 0;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kUnreadCountKey, 0);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

class UnreadTipsNotifier extends StateNotifier<int> {
  StreamSubscription? _subscription;

  UnreadTipsNotifier() : super(0) {
    _loadCount();
    _subscribe();
  }

  static const _kUnreadCountKey = 'unread_tips_count';

  void _subscribe() {
    _subscription?.cancel();
    _subscription =
        NotificationService.instance.messageStream.listen((message) {
      final title = message.notification?.title ?? '';
      // Only increment for F&O Tip notifications
      if (title.contains('F&O Tip')) {
        increment();
      }
    });
  }

  Future<void> _loadCount() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getInt(_kUnreadCountKey) ?? 0;
  }

  Future<void> increment() async {
    state++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kUnreadCountKey, state);
  }

  Future<void> reset() async {
    state = 0;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kUnreadCountKey, 0);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final unreadNiftyTipsCountProvider =
    StateNotifierProvider<UnreadNiftyTipsNotifier, int>((ref) {
  return UnreadNiftyTipsNotifier();
});

final unreadTipsCountProvider =
    StateNotifierProvider<UnreadTipsNotifier, int>((ref) {
  return UnreadTipsNotifier();
});
