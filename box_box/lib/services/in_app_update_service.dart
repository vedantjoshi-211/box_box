// =============================================================================
// BOX BOX — Mandatory In-App Update Service
// =============================================================================
// Forces users on older Play Store versions to update before using the app.
// - Checks on HomeScreen startup AND whenever the app resumes.
// - Uses Google Play's Immediate (blocking) update flow.
// - Handles developerTriggeredUpdateInProgress (if user exited mid-update).
// - If the user denies/cancels or the flow fails, displays a non-dismissible
//   "UPDATE REQUIRED" screen so they cannot run the older version.
// - Gracefully ignores non-Play-Store builds (debug/sideloaded APKs).
// =============================================================================

import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class InAppUpdateService {
  InAppUpdateService._();
  static final instance = InAppUpdateService._();

  bool _isChecking = false;
  bool _isDialogVisible = false;

  /// Call on HomeScreen mount and on AppLifecycleState.resumed.
  /// Silently fails on non-Play-Store builds (debug/local/sideloaded)
  /// so development is unaffected.
  Future<void> checkForUpdate(BuildContext context) async {
    if (_isChecking) return;
    _isChecking = true;

    try {
      final info = await InAppUpdate.checkForUpdate();

      final needsUpdate =
          info.updateAvailability == UpdateAvailability.updateAvailable ||
          info.updateAvailability ==
              UpdateAvailability.developerTriggeredUpdateInProgress;

      if (!needsUpdate) return;

      if (info.immediateUpdateAllowed) {
        final result = await InAppUpdate.performImmediateUpdate();
        if (result != AppUpdateResult.success && context.mounted) {
          await _showForceUpdateDialog(context);
        }
      } else if (context.mounted) {
        // Fallback if Play reports updateAvailable but immediateUpdateAllowed is false
        await _showForceUpdateDialog(context);
      }
    } catch (e) {
      // Gracefully ignore: debug builds, sideloaded APKs, or Play Store unavailable.
      debugPrint('ℹ️ InAppUpdate: $e');
    } finally {
      _isChecking = false;
    }
  }

  /// Non-dismissible blocking dialog preventing use of an outdated version.
  Future<void> _showForceUpdateDialog(BuildContext context) async {
    if (_isDialogVisible || !context.mounted) return;
    _isDialogVisible = true;

    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: const Color(0xFF171719),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
              side: BorderSide(color: Color(0xFFE10600), width: 1.5),
            ),
            title: const Row(
              children: [
                Icon(Icons.system_update, color: Color(0xFFE10600), size: 24),
                SizedBox(width: 10),
                Text(
                  'UPDATE REQUIRED',
                  style: TextStyle(
                    color: Color(0xFFF4F2ED),
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
            content: const Text(
              'A newer version of BOX BOX is available on Google Play. '
              'You must update the app to continue using it.',
              style: TextStyle(
                color: Color(0xFFB5B5BC),
                fontSize: 14,
                height: 1.45,
              ),
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE10600),
                    foregroundColor: Colors.white,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    try {
                      final result = await InAppUpdate.performImmediateUpdate();
                      if (result == AppUpdateResult.success &&
                          dialogContext.mounted) {
                        Navigator.of(dialogContext).pop();
                      }
                    } catch (_) {
                      // Fallback: open the app's Play Store listing directly
                      await _openPlayStore();
                    }
                  },
                  child: const Text(
                    'UPDATE NOW',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } finally {
      _isDialogVisible = false;
    }
  }

  Future<void> _openPlayStore() async {
    try {
      final pkg = (await PackageInfo.fromPlatform()).packageName;
      final marketUri = Uri.parse('market://details?id=$pkg');
      if (await canLaunchUrl(marketUri)) {
        await launchUrl(marketUri, mode: LaunchMode.externalApplication);
        return;
      }
      final webUri = Uri.parse(
        'https://play.google.com/store/apps/details?id=$pkg',
      );
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('ℹ️ Open Play Store error: $e');
    }
  }
}
