import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:in_app_update/in_app_update.dart';
import '../ui/theme.dart';

class UpdateService {
  static bool _checked = false;

  /// Checks Google Play for a newer version once per app launch and starts a
  /// flexible background update if one is available. Safely no-ops on non-Android
  /// platforms, debug/sideloaded builds, or when offline.
  static Future<void> checkForUpdate(BuildContext context) async {
    if (_checked) return;
    _checked = true;
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability != UpdateAvailability.updateAvailable) {
        return;
      }

      if (info.flexibleUpdateAllowed) {
        await InAppUpdate.startFlexibleUpdate();
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Workshop.walnut,
            duration: const Duration(seconds: 10),
            content: const Text(
              'A new workshop update is ready.',
              style: TextStyle(color: Workshop.chalk),
            ),
            action: SnackBarAction(
              label: 'Restart',
              textColor: Workshop.lantern,
              onPressed: () {
                InAppUpdate.completeFlexibleUpdate().catchError((_) {});
              },
            ),
          ),
        );
      } else if (info.immediateUpdateAllowed) {
        await InAppUpdate.performImmediateUpdate();
      }
    } catch (_) {
      // Ignore on debug/sideloaded installs or when Play Store is unavailable.
    }
  }
}
