import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';
import '../network/market_data_service.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    print("Background Task executing: $task");

    // Create service instance
    final service = MarketDataService();

    try {
      // Fetch open IPOs which automatically fetches and calculates GMP
      await service.fetchIpos('open');

      // In a real application, you might want to save these results to
      // a local database (like Drift) or your own backend so the UI
      // can show the latest cached background results.

      return Future.value(true);
    } catch (e) {
      print("Background Task failed: $e");
      return Future.value(false);
    }
  });
}

class BackgroundService {
  static const String taskName = "com.mpcreative.dit.ipo_gmp_task";

  static Future<void> init() async {
    if (kIsWeb) return;
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: true, // Set to false in production
    );
  }

  static Future<void> scheduleIpoUpdate() async {
    if (kIsWeb) return;
    await Workmanager().registerPeriodicTask(
      "1",
      taskName,
      frequency: const Duration(hours: 1),
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );
  }
}
