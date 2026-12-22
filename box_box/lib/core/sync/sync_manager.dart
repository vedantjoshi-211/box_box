// =============================================================================
// BOX BOX — Centralized Offline-First Sync Manager
// =============================================================================
// Coordinates:
//   • First-launch seeding (never overwrites live data)
//   • Launch, app resume, connectivity restoration & pull-to-refresh syncs
//   • Adaptive schedule phase detection (live / race weekend / off-season)
//   • Proactive prefetch of upcoming race weekend, standings, drivers & news
//   • Clean resource disposal
// =============================================================================

import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import '../../core/caching/cache_policy.dart';
import '../../core/caching/image_cache_manager.dart';
import '../../core/database/app_database.dart';
import '../../core/network/dio_client.dart';
import '../../core/utils/time_utils.dart';
import '../../data/api/openf1_service.dart';
import '../../data/repositories/offline_repositories.dart';
import 'background_sync.dart';
import 'season_config.dart';
import 'seed_data.dart';
import 'sync_coordinator.dart';

class SyncManager with WidgetsBindingObserver {
  final AppDatabase db;
  final SyncCoordinator coordinator;
  final OfflineMeetingsRepository meetingsRepo;
  final OfflineSessionsRepository sessionsRepo;
  final OfflineDriversRepository driversRepo;
  final OfflineStandingsRepository standingsRepo;
  final OfflineNewsRepository newsRepo;
  final OfflineResultsRepository resultsRepo;

  StreamSubscription<List<ConnectivityResult>>? _connSub;
  Timer? _adaptiveTimer;
  bool _wasOffline = false;
  bool _started = false;
  bool _isSyncing = false;
  DateTime? _lastOverallSyncUtc;
  SeasonPhase _currentPhase = SeasonPhase.offSeason;

  final _syncStateController = StreamController<SyncStatusSnapshot>.broadcast();

  SyncManager._({
    required this.db,
    required this.coordinator,
    required this.meetingsRepo,
    required this.sessionsRepo,
    required this.driversRepo,
    required this.standingsRepo,
    required this.newsRepo,
    required this.resultsRepo,
  });

  static SyncManager? _instance;

  static SyncManager get instance {
    if (_instance != null) return _instance!;
    final db = AppDatabase.instance;
    final coordinator = SyncCoordinator(db: db, maxConcurrent: 2);
    final openF1 = OpenF1Service(DioClient.getInstance());
    _instance = SyncManager._(
      db: db,
      coordinator: coordinator,
      meetingsRepo: OfflineMeetingsRepository(db, openF1, coordinator),
      sessionsRepo: OfflineSessionsRepository(db, openF1, coordinator),
      driversRepo: OfflineDriversRepository(db, openF1, coordinator),
      standingsRepo: OfflineStandingsRepository(db, openF1, coordinator),
      newsRepo: OfflineNewsRepository(db, coordinator),
      resultsRepo: OfflineResultsRepository(db, openF1, coordinator),
    );
    return _instance!;
  }

  /// Creates an isolated SyncManager for tests.
  factory SyncManager.forTesting({
    required AppDatabase db,
    required OpenF1Service openF1,
    required SyncCoordinator coordinator,
  }) {
    return SyncManager._(
      db: db,
      coordinator: coordinator,
      meetingsRepo: OfflineMeetingsRepository(db, openF1, coordinator),
      sessionsRepo: OfflineSessionsRepository(db, openF1, coordinator),
      driversRepo: OfflineDriversRepository(db, openF1, coordinator),
      standingsRepo: OfflineStandingsRepository(db, openF1, coordinator),
      newsRepo: OfflineNewsRepository(db, coordinator),
      resultsRepo: OfflineResultsRepository(db, openF1, coordinator),
    );
  }

  Stream<SyncStatusSnapshot> get statusStream => _syncStateController.stream;
  bool get isSyncing => _isSyncing;
  SeasonPhase get currentPhase => _currentPhase;
  DateTime? get lastOverallSyncUtc => _lastOverallSyncUtc;

  void _emitStatus({String? lastError}) {
    if (_syncStateController.isClosed) return;
    _syncStateController.add(SyncStatusSnapshot(
      isSyncing: _isSyncing,
      phase: _currentPhase,
      lastSuccessUtc: _lastOverallSyncUtc,
      lastError: lastError,
    ));
  }

  /// Call once in `main()` before `runApp()`. Seeds offline DB immediately
  /// so the very first frame renders real 2027 data even in airplane mode!
  Future<void> initialize() async {
    if (_started) return;
    _started = true;

    // 1. Seed verified 2027 data locally (never overwrites live data)
    await SeedData.seedIfNeeded(db);

    // 2. Load any configured season override from app_state
    final overrideRaw = await db.getAppState('configured_season_override');
    final overrideYear = int.tryParse(overrideRaw ?? '');
    if (overrideYear != null && overrideYear >= 2020) {
      SeasonConfig.setOverrideSeason(overrideYear);
    }

    // 3. Observe app lifecycle (foreground resume triggers gentle SWR refresh)
    WidgetsBinding.instance.addObserver(this);

    // 4. Observe connectivity restoration (offline -> online triggers sync!)
    final connectivity = Connectivity();
    final initial = await connectivity.checkConnectivity();
    _wasOffline = initial.isEmpty || initial.every((r) => r == ConnectivityResult.none);

    _connSub = connectivity.onConnectivityChanged.listen((results) {
      final offline = results.isEmpty || results.every((r) => r == ConnectivityResult.none);
      if (_wasOffline && !offline) {
        debugPrint('📶 Connectivity restored — triggering background sync');
        syncAll(reason: 'reconnect');
      }
      _wasOffline = offline;
    });

    // 5. Register best-effort periodic WorkManager sync
    BackgroundSyncService.initialize();

    // 6. Start adaptive background scheduler & fire initial non-blocking SWR sync
    unawaited(_refreshPhaseAndSchedule());
    if (!_wasOffline) {
      unawaited(syncAll(reason: 'launch'));
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      syncAll(reason: 'resume');
    }
  }

  /// Determines liveSession / raceWeekend / upcomingRaceWeek / offSeason
  /// purely from locally stored UTC session timestamps.
  Future<SeasonPhase> detectSeasonPhase(int year) async {
    final sessions = await db.getSessionsForYear(year);
    final now = getAppNow();
    for (final s in sessions) {
      if (SeasonConfig.isSessionLive(s.dateStartUtc, s.dateEndUtc, nowUtc: now)) {
        return SeasonPhase.liveSession;
      }
    }
    final meetings = await db.getMeetingsForYear(year);
    for (final m in meetings) {
      final start = m.dateStartUtc?.toUtc();
      final end = m.dateEndUtc?.toUtc();
      if (start == null || end == null) continue;
      if (now.isAfter(start.subtract(const Duration(hours: 12))) &&
          now.isBefore(end.add(const Duration(hours: 12)))) {
        return SeasonPhase.raceWeekend;
      }
      if (start.isAfter(now) && start.difference(now).inDays <= 7) {
        return SeasonPhase.upcomingRaceWeek;
      }
    }
    return SeasonPhase.offSeason;
  }

  Future<void> _refreshPhaseAndSchedule() async {
    final year = SeasonConfig.activeSeasonYear();
    _currentPhase = await detectSeasonPhase(year);
    final interval = CachePolicies.syncIntervalForPhase(_currentPhase);
    _adaptiveTimer?.cancel();
    _adaptiveTimer = Timer.periodic(interval, (_) {
      syncAll(reason: 'scheduled_${_currentPhase.name}');
    });
  }

  /// Performs a full SWR sync cycle for the active season.
  /// Safe to call repeatedly — deduplicated, concurrency-limited, never throws.
  Future<void> syncAll({bool force = false, String reason = 'manual'}) async {
    if (_isSyncing && !force) return;
    _isSyncing = true;
    _emitStatus();

    final year = SeasonConfig.activeSeasonYear();
    String? lastError;

    try {
      _currentPhase = await detectSeasonPhase(year);
      debugPrint('🔄 SyncManager [$reason] year=$year phase=${_currentPhase.name}');

      // Order matters: meetings & sessions first, then drivers, then standings
      // (so standings can map driver names/teams and know completed race keys).
      final outcomes = <SyncOutcome>[
        await meetingsRepo.syncYear(year, phase: _currentPhase, force: force),
        await sessionsRepo.syncYear(year, phase: _currentPhase, force: force),
        await driversRepo.syncLatest(year, phase: _currentPhase, force: force),
        await standingsRepo.syncDriverStandings(year, phase: _currentPhase, force: force),
        await standingsRepo.syncConstructorStandings(year, phase: _currentPhase, force: force),
        await newsRepo.syncCategory('all', phase: _currentPhase, force: force),
      ];

      final anySuccess = outcomes.any((o) => o.succeeded);
      final failed = outcomes.where((o) => !o.succeeded && o.error != null).toList();
      if (anySuccess) {
        _lastOverallSyncUtc = DateTime.now().toUtc();
      }
      if (failed.isNotEmpty) {
        lastError = failed.first.error;
      }

      // Opportunistically trim old cached images
      unawaited(BoxBoxImageCache.trimOldFiles());
    } catch (e) {
      lastError = e.toString();
      debugPrint('⚠️ SyncManager error [$reason]: $e');
    } finally {
      _isSyncing = false;
      _emitStatus(lastError: lastError);
    }
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _connSub?.cancel();
    _adaptiveTimer?.cancel();
    _syncStateController.close();
  }
}

class SyncStatusSnapshot {
  final bool isSyncing;
  final SeasonPhase phase;
  final DateTime? lastSuccessUtc;
  final String? lastError;

  const SyncStatusSnapshot({
    required this.isSyncing,
    required this.phase,
    this.lastSuccessUtc,
    this.lastError,
  });
}
