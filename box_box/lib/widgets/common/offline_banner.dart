// =============================================================================
// BOX BOX — Brutalistic Offline Banner & Last-Updated Strip
// =============================================================================
// Non-intrusive 0px indicator showing offline state, subtle sync progress bar,
// last successful sync timestamp, and one-tap manual retry.
// Never blocks or replaces cached content!
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../core/connectivity/connectivity_service.dart';
import '../../core/sync/sync_manager.dart';
import '../../core/theme/app_theme.dart';

final syncStatusProvider = StreamProvider<SyncStatusSnapshot>((ref) {
  return SyncManager.instance.statusStream;
});

class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(isOnlineProvider);
    final syncStatus = ref.watch(syncStatusProvider).value;
    final isSyncing = syncStatus?.isSyncing ?? SyncManager.instance.isSyncing;
    final lastSync = syncStatus?.lastSuccessUtc ?? SyncManager.instance.lastOverallSyncUtc;

    if (isOnline && !isSyncing) {
      return const SizedBox.shrink();
    }

    if (isOnline && isSyncing) {
      // Hairline 2px racing-red sync bar — zero layout shift, zero blocking spinner
      return const SizedBox(
        height: 2,
        width: double.infinity,
        child: LinearProgressIndicator(
          color: AppColors.f1Red,
          backgroundColor: AppColors.backgroundElevated,
        ),
      );
    }

    final updatedText = lastSync != null
        ? ' • UPDATED ${timeago.format(lastSync.toLocal()).toUpperCase()}'
        : ' • SAVED DATA';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.f1Red.withValues(alpha: 0.14),
        border: const Border(
          bottom: BorderSide(color: AppColors.f1Red, width: 1),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            color: AppColors.f1Red,
            size: 15,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'OFFLINE$updatedText',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.monoSmall.copyWith(
                color: Colors.white,
                fontSize: 9.5,
                letterSpacing: 0.6,
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              ref.invalidate(internetConnectivityProvider);
              SyncManager.instance.syncAll(force: true, reason: 'offline_retry');
            },
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.f1Red, width: 1),
              ),
              child: Text(
                'RETRY',
                style: AppTypography.monoSmall.copyWith(
                  color: AppColors.racingGold,
                  fontSize: 9.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Prominent offline notice card for secondary screens when needed.
class OfflineBannerProminent extends ConsumerWidget {
  const OfflineBannerProminent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(isOnlineProvider);
    if (isOnline) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        border: Border.all(color: AppColors.f1Red, width: 1.5),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off_rounded, color: AppColors.f1Red, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "YOU'RE OFFLINE",
                  style: AppTypography.monoSmall.copyWith(
                    color: AppColors.f1Red,
                    fontSize: 10.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Showing locally saved data. Pull to refresh when reconnected.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              ref.invalidate(internetConnectivityProvider);
              SyncManager.instance.syncAll(force: true, reason: 'offline_retry');
            },
            child: Text(
              'RETRY',
              style: AppTypography.monoSmall.copyWith(
                color: AppColors.racingGold,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
