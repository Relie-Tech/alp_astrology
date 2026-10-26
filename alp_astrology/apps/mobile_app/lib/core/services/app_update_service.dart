import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';

/// Service to handle official Google Play In-App Updates for Android.
abstract final class AppUpdateService {
  /// Checks for available updates on Google Play Store and prompts the user.
  /// Safely ignores web and non-Android platforms, and fails silently if offline.
  static Future<void> checkForUpdate() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        if (info.immediateUpdateAllowed) {
          await InAppUpdate.performImmediateUpdate();
        } else if (info.flexibleUpdateAllowed) {
          await InAppUpdate.startFlexibleUpdate();
          await InAppUpdate.completeFlexibleUpdate();
        }
      }
    } catch (e) {
      // Gracefully ignored on sideloaded builds, emulator, or when offline.
      debugPrint('[AppUpdateService] In-app update check completed: $e');
    }
  }
}
