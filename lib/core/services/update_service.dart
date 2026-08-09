import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';

class UpdateService {
  UpdateService._();

  static final UpdateService instance = UpdateService._();

  Future<void> checkForUpdate() async {
    if (kIsWeb || !defaultTargetPlatform.toString().contains('android')) {
      return;
    }

    try {
      debugPrint('Checking for app updates...');
      final info = await InAppUpdate.checkForUpdate();

      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        debugPrint('Update available: ${info.availableVersionCode}');

        if (info.immediateUpdateAllowed) {
          debugPrint('Performing immediate update...');
          await InAppUpdate.performImmediateUpdate();
        } else if (info.flexibleUpdateAllowed) {
          debugPrint('Starting flexible update...');
          await InAppUpdate.startFlexibleUpdate();
          debugPrint('Flexible update downloaded. Completing...');
          await InAppUpdate.completeFlexibleUpdate();
        }
      } else {
        debugPrint('App is up to date.');
      }
    } catch (e) {
      debugPrint('In-App Update Error: $e');
    }
  }
}
