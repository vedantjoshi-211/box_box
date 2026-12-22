// =============================================================================
// BOX BOX — Best-Effort Background Sync (WorkManager)
// =============================================================================
// Registers a periodic background task on Android & iOS to keep calendar,
// standings, drivers, and news warm even when the app hasn't been opened.
// Gracefully no-ops on web/desktop or if platform background limits apply.
// =============================================================================

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';
import '../caching/cache_policy.dart';
import '../database/app_database.dart';
import 'season_config.dart';
import 'seed_data.dart';
import '../../data/api/openf1_service.dart';
import '../network/dio_client.dart';
import '../../data/repositories/offline_repositories.dart';
import 'sync_coordinator.dart';

const String kBoxBoxBgSyncTask = 'com.vedant.boxbox.periodicSync';
const String kBoxBoxBgSyncUniqueName = 'boxbox_offline_sync_periodic';

@pragma('vm:entry-point')
void boxBoxBackgroundDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    try {
      debugPrint('🔄 [WorkManager] Executing background task: $taskName');
      final db = AppDatabase.instance;
      await SeedData.seedIfNeeded(db);

      final coordinator = SyncCoordinator(db: db, maxConcurrent: 1);
      final openF1 = OpenF1Service(DioClient.getInstance());
      final activeYear = SeasonConfig.activeSeasonYear();

      final meetingsRepo = OfflineMeetingsRepository(db, openF1, coordinator);
      final sessionsRepo = OfflineSessionsRepository(db, openF1, coordinator);
      final driversRepo = OfflineDriversRepository(db, openF1, coordinator);
      final standingsRepo = OfflineStandingsRepository(db, openF1, coordinator);
      final newsRepo = OfflineNewsRepository(db, coordinator);

      await meetingsRepo.syncYear(activeYear, phase: SeasonPhase.upcomingRaceWeek);
      await sessionsRepo.syncYear(activeYear, phase: SeasonPhase.upcomingRaceWeek);
      await driversRepo.syncLatest(activeYear, phase: SeasonPhase.upcomingRaceWeek);
      await standingsRepo.syncDriverStandings(activeYear, phase: SeasonPhase.upcomingRaceWeek);
      await standingsRepo.syncConstructorStandings(activeYear, phase: SeasonPhase.upcomingRaceWeek);
      await newsRepo.syncCategory('all', phase: SeasonPhase.upcomingRaceWeek);

      debugPrint('✅ [WorkManager] Background sync completed cleanly');
      return true;
    } catch (e) {
      debugPrint('⚠️ [WorkManager] Background sync error (will retry later): $e');
      // Return true to prevent aggressive OS retry loops; SyncCoordinator tracks backoff
      return true;
    }
  });
}

class BackgroundSyncService {
  BackgroundSyncService._();

  static bool _initialized = false;

  static bool get isSupportedPlatform {
    if (kIsWeb) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  /// Initializes WorkManager and registers periodic offline sync.
  static Future<void> initialize({
    Duration frequency = CachePolicies.backgroundSyncInterval,
  }) async {
    if (_initialized || !isSupportedPlatform) return;
    try {
      await Workmanager().initialize(
        boxBoxBackgroundDispatcher,
      );
      await Workmanager().registerPeriodicTask(
        kBoxBoxBgSyncUniqueName,
        kBoxBoxBgSyncTask,
        frequency: frequency,
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
        constraints: Constraints(
          networkType: NetworkType.connected,
          requiresBatteryNotLow: true,
        ),
        backoffPolicy: BackoffPolicy.exponential,
        backoffPolicyDelay: const Duration(minutes: 15),
      );
      _initialized = true;
      debugPrint('✅ WorkManager periodic sync registered (${frequency.inMinutes}m)');
    } catch (e) {
      debugPrint('⚠️ WorkManager init skipped (non-fatal): $e');
    }
  }
}
