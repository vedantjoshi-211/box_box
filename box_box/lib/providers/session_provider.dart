import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/sync/season_config.dart';
import '../core/sync/sync_manager.dart';
import '../core/utils/time_utils.dart';
import '../data/models/session_model.dart';

/// Reactive SWR stream of all sessions for the active season (Drift SQLite SSoT).
final allSessionsProvider = StreamProvider<List<SessionModel>>((ref) {
  final manager = SyncManager.instance;
  final activeYear = getActiveSeasonYear();

  unawaited(manager.sessionsRepo.syncYear(activeYear, phase: manager.currentPhase));
  return manager.sessionsRepo.watchSessionsForYear(activeYear);
});

/// Reactive SWR stream of all sessions for a specific Grand Prix meeting.
final sessionsForMeetingProvider =
    StreamProvider.family<List<SessionModel>, int>((ref, meetingKey) {
  final manager = SyncManager.instance;
  final activeYear = getActiveSeasonYear();

  unawaited(manager.sessionsRepo.syncYear(activeYear, phase: manager.currentPhase));
  return manager.sessionsRepo.watchSessionsForMeeting(meetingKey);
});

/// Most relevant session to display (live > latest completed > next upcoming GP).
/// Strictly excludes Pre-Season Testing ("Day 1", "Day 2", ...) so Results shows
/// real Grand Prix weekends and dates.
final latestSessionProvider = FutureProvider<SessionModel?>((ref) async {
  final raw = await ref.watch(allSessionsProvider.future);
  final sessions = raw
      .where((s) => !SeasonConfig.isTestingSession(s.sessionName, s.sessionType))
      .toList();
  if (sessions.isEmpty) return null;

  final liveSessions = sessions.where((s) => s.isLive).toList();
  if (liveSessions.isNotEmpty) return liveSessions.first;

  final completedSessions = sessions.where((s) => s.isCompleted).toList();
  if (completedSessions.isNotEmpty) {
    completedSessions.sort(
      (a, b) => (b.dateEnd ?? b.dateStart ?? DateTime(0))
          .compareTo(a.dateEnd ?? a.dateStart ?? DateTime(0)),
    );
    return completedSessions.first;
  }

  final upcomingSessions = sessions.where((s) => s.isUpcoming).toList();
  if (upcomingSessions.isNotEmpty) {
    upcomingSessions.sort(
      (a, b) => (a.dateStart ?? DateTime(0)).compareTo(b.dateStart ?? DateTime(0)),
    );
    return upcomingSessions.first;
  }

  return sessions.first;
});

/// Next Race session for countdown (derived locally using stored UTC timestamps).
final nextRaceSessionProvider = FutureProvider<SessionModel?>((ref) async {
  final raw = await ref.watch(allSessionsProvider.future);
  final now = getAppNow();
  final raceSessions = raw
      .where((s) => s.sessionName.toLowerCase().trim() == 'race')
      .toList();
  if (raceSessions.isEmpty) return null;

  final upcoming = raceSessions.where((s) {
    final end = s.dateEnd ?? s.dateStart;
    return end != null && end.isAfter(now);
  }).toList();

  if (upcoming.isNotEmpty) {
    upcoming.sort(
      (a, b) => (a.dateStart ?? DateTime(0)).compareTo(b.dateStart ?? DateTime(0)),
    );
    return upcoming.first;
  }

  raceSessions.sort(
    (a, b) => (a.dateStart ?? DateTime(0)).compareTo(b.dateStart ?? DateTime(0)),
  );
  return raceSessions.last;
});
