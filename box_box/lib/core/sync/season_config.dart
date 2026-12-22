// =============================================================================
// BOX BOX — Configurable Season Management
// =============================================================================
// Supports starting on 2027 without permanently hardcoding it, runtime override,
// and automatic future season rollover after each season finale.
// =============================================================================

import '../utils/time_utils.dart';

class SeasonConfig {
  SeasonConfig._();

  /// Minimum baseline season for this app build.
  static const int defaultBaseSeason = 2027;

  /// Optional explicit override loaded from persisted app_state (or tests).
  static int? _overrideSeasonYear;

  /// Set or clear an explicit season override (e.g. from settings or tests).
  static void setOverrideSeason(int? year) {
    _overrideSeasonYear = year;
  }

  static int? get overrideSeasonYear => _overrideSeasonYear;

  /// Returns the currently active championship season year.
  /// - Uses explicit override if configured.
  /// - Otherwise rolls forward after mid-December (e.g. Dec 14, 2026 -> 2027,
  ///   Dec 14, 2027 -> 2028) and never drops below [defaultBaseSeason]
  ///   unless explicitly overridden.
  static int activeSeasonYear({DateTime? nowUtc}) {
    if (_overrideSeasonYear != null) return _overrideSeasonYear!;
    final now = nowUtc ?? getAppNow();
    final computed = (now.month == 12 && now.day >= 14) ? now.year + 1 : now.year;
    return computed < defaultBaseSeason ? defaultBaseSeason : computed;
  }

  /// Checks whether a session represents pre-season testing rather than a GP.
  static bool isTestingSession(String sessionName, String sessionType) {
    final name = sessionName.toLowerCase().trim();
    final type = sessionType.toLowerCase().trim();
    return name.startsWith('day ') || type.contains('test');
  }

  /// Checks whether a meeting represents pre-season testing.
  static bool isTestingMeeting(String meetingName) {
    return meetingName.toLowerCase().contains('testing');
  }

  /// Local UTC-based session state classification (never trusts device local offset).
  static bool isSessionLive(DateTime? startUtc, DateTime? endUtc, {DateTime? nowUtc}) {
    if (startUtc == null || endUtc == null) return false;
    final now = nowUtc ?? getAppNow();
    return now.isAfter(startUtc.toUtc()) && now.isBefore(endUtc.toUtc());
  }

  static bool isSessionCompleted(DateTime? endUtc, {DateTime? nowUtc}) {
    if (endUtc == null) return false;
    final now = nowUtc ?? getAppNow();
    return now.isAfter(endUtc.toUtc());
  }

  static bool isSessionUpcoming(DateTime? startUtc, {DateTime? nowUtc}) {
    if (startUtc == null) return false;
    final now = nowUtc ?? getAppNow();
    return now.isBefore(startUtc.toUtc());
  }
}
