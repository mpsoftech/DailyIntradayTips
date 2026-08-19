import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'firebase_options.dart';
import 'app.dart';
import 'core/services/background_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/update_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Handle Flutter errors
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    if (kDebugMode) {
      print('Flutter Error: ${details.exception}');
      print('Stack trace: ${details.stack}');
    }
  };

  // Handle platform/async errors
  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) {
      print('Platform Error: $error');
      print('Stack trace: $stack');
    }
    return true;
  };

  print("Starting application initialization...");

  try {
    print("Starting Firebase initialization...");
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).timeout(const Duration(seconds: 10));
    print("Firebase initialized successfully");

    if (!kIsWeb) {
      // Initialize Mobile Ads
      await MobileAds.instance.initialize();
      print("Mobile Ads initialized");

      // Initialize notification service
      print("Initializing NotificationService...");
      await NotificationService.instance.init();
    }
  } catch (e) {
    print("Initialization error: $e");
  }

  if (!kIsWeb) {
    // Initialize background service for IPO GMP updates
    print("Initializing BackgroundService...");
    await BackgroundService.init();
    await BackgroundService.scheduleIpoUpdate();

    // Check for app updates
    UpdateService.instance.checkForUpdate();
  }

  runApp(const ProviderScope(child: DitApp()));
}
