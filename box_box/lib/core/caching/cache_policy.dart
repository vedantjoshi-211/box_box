// =============================================================================
// BOX BOX — Cache Policies & Adaptive Sync Intervals
// =============================================================================
// Centralized, configurable TTLs, size limits, and adaptive refresh cadence
// based on F1 season phase (live session / race weekend / off-season).
// =============================================================================

enum SeasonPhase {
  liveSession,
  raceWeekend,
  upcomingRaceWeek,
  offSeason,
}

class CachePolicy {
  final String keyPrefix;
  final Duration staleAfter;
  final Duration hardExpireAfter; // Informational only — expired data stays visible!
  final Duration minRefetchGap;
  final int maxRetries;

  const CachePolicy({
    required this.keyPrefix,
    required this.staleAfter,
    required this.hardExpireAfter,
    this.minRefetchGap = const Duration(seconds: 20),
    this.maxRetries = 3,
  });
}

class CachePolicies {
  CachePolicies._();

  // Feature-specific expiration policies
  static const meetings = CachePolicy(
    keyPrefix: 'meetings',
    staleAfter: Duration(hours: 12),
    hardExpireAfter: Duration(days: 30),
    minRefetchGap: Duration(minutes: 5),
  );

  static const sessions = CachePolicy(
    keyPrefix: 'sessions',
    staleAfter: Duration(hours: 6),
    hardExpireAfter: Duration(days: 14),
    minRefetchGap: Duration(minutes: 2),
  );

  static const drivers = CachePolicy(
    keyPrefix: 'drivers',
    staleAfter: Duration(hours: 24),
    hardExpireAfter: Duration(days: 30),
    minRefetchGap: Duration(minutes: 10),
  );

  static const driverStandings = CachePolicy(
    keyPrefix: 'driver_standings',
    staleAfter: Duration(hours: 2),
    hardExpireAfter: Duration(days: 7),
    minRefetchGap: Duration(minutes: 2),
  );

  static const constructorStandings = CachePolicy(
    keyPrefix: 'constructor_standings',
    staleAfter: Duration(hours: 2),
    hardExpireAfter: Duration(days: 7),
    minRefetchGap: Duration(minutes: 2),
  );

  static const news = CachePolicy(
    keyPrefix: 'news',
    staleAfter: Duration(minutes: 30),
    hardExpireAfter: Duration(days: 7),
    minRefetchGap: Duration(minutes: 2),
  );

  static const resultsSnapshot = CachePolicy(
    keyPrefix: 'results',
    staleAfter: Duration(minutes: 1),
    hardExpireAfter: Duration(days: 30),
    minRefetchGap: Duration(seconds: 10),
  );

  // Image cache limits
  static const int maxImageCacheObjects = 200;
  static const Duration imageCacheStalePeriod = Duration(days: 14);
  static const int maxAvatarCacheObjects = 80;
  static const Duration avatarCacheStalePeriod = Duration(days: 30);

  // Adaptive sync interval by F1 schedule phase
  static Duration syncIntervalForPhase(SeasonPhase phase) {
    switch (phase) {
      case SeasonPhase.liveSession:
        return const Duration(seconds: 30);
      case SeasonPhase.raceWeekend:
        return const Duration(minutes: 5);
      case SeasonPhase.upcomingRaceWeek:
        return const Duration(minutes: 30);
      case SeasonPhase.offSeason:
        return const Duration(hours: 6);
    }
  }

  /// Effective TTL adjusted for live race weekends vs off-season.
  static Duration effectiveStaleAfter(CachePolicy policy, SeasonPhase phase) {
    if (phase == SeasonPhase.liveSession) {
      if (policy.keyPrefix == 'driver_standings' ||
          policy.keyPrefix == 'constructor_standings') {
        return const Duration(minutes: 5);
      }
      if (policy.keyPrefix == 'results') {
        return const Duration(seconds: 10);
      }
    } else if (phase == SeasonPhase.raceWeekend) {
      if (policy.keyPrefix == 'sessions') return const Duration(minutes: 30);
      if (policy.keyPrefix == 'driver_standings' ||
          policy.keyPrefix == 'constructor_standings') {
        return const Duration(minutes: 15);
      }
      if (policy.keyPrefix == 'news') return const Duration(minutes: 15);
    }
    return policy.staleAfter;
  }

  // WorkManager minimum periodic frequency on Android is 15 minutes.
  static const Duration backgroundSyncInterval = Duration(hours: 3);
  static const Duration backgroundSyncRaceWeekendInterval = Duration(minutes: 30);
}
