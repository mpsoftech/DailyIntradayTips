import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';
import 'app.dart';
import 'core/services/background_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  print("Starting Firebase initialization...");

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).timeout(const Duration(seconds: 10));
    print("Firebase initialized successfully");
  } catch (e) {
    print("Firebase initialization error or timeout: $e");
  }

  // Initialize background service for IPO GMP updates
  print("Initializing BackgroundService...");
  await BackgroundService.init();
  await BackgroundService.scheduleIpoUpdate();

  runApp(const ProviderScope(child: DitApp()));
}
