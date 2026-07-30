import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';
import 'app.dart';
import 'core/services/background_service.dart';
import 'core/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  print("Starting Firebase initialization...");

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).timeout(const Duration(seconds: 10));
    print("Firebase initialized successfully");

    if (kReleaseMode) {
      await FirebaseDatabase.instance.ref('Live/app_config/status').set('Live');
      print("Database status set to Live (Release Mode)");
    } else {
      await FirebaseDatabase.instance.ref('Dev/app_config/status').set('Dev');
      print("Database status set to Dev (Debug Mode)");
    }

    // Initialize notification service
    print("Initializing NotificationService...");
    await NotificationService.instance.init();
  } catch (e) {
    print("Firebase initialization error or timeout: $e");
  }

  // Initialize background service for IPO GMP updates
  print("Initializing BackgroundService...");
  await BackgroundService.init();
  await BackgroundService.scheduleIpoUpdate();

  runApp(const ProviderScope(child: DitApp()));
}
