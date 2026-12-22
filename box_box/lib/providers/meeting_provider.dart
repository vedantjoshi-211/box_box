import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/sync/season_config.dart';
import '../core/sync/sync_manager.dart';
import '../core/utils/time_utils.dart';
import '../data/models/meeting_model.dart';
import 'session_provider.dart';

/// Reactive SWR stream of all meetings for the active season (Drift SQLite SSoT).
/// Emits cached/seed rows immediately, then refreshes asynchronously in background.
final meetingsProvider = StreamProvider<List<MeetingModel>>((ref) {
  final manager = SyncManager.instance;
  final activeYear = getActiveSeasonYear();

  unawaited(manager.meetingsRepo.syncYear(activeYear, phase: manager.currentPhase));

  return manager.meetingsRepo.watchMeetings(activeYear).map((rows) {
    final sorted = List<MeetingModel>.from(rows)
      ..sort((a, b) => (a.dateStart ?? DateTime(0)).compareTo(b.dateStart ?? DateTime(0)));
    return sorted;
  });
});

/// First upcoming (next) Grand Prix meeting (excluding Pre-Season Testing).
/// Derived reactively from local Drift meetings + sessions.
final nextMeetingProvider = FutureProvider<MeetingModel?>((ref) async {
  final meetings = await ref.watch(meetingsProvider.future);
  final raceMeetings =
      meetings.where((m) => !SeasonConfig.isTestingMeeting(m.meetingName)).toList();
  if (raceMeetings.isEmpty) return null;

  final allSessions = ref.watch(allSessionsProvider).asData?.value ?? [];
  final now = getAppNow();

  return raceMeetings.firstWhere(
    (m) {
      final meetingSessions =
          allSessions.where((s) => s.meetingKey == m.meetingKey).toList();
      if (meetingSessions.isNotEmpty) {
        final raceSession = meetingSessions.lastWhere(
          (s) => s.sessionName.toLowerCase() == 'race',
          orElse: () => meetingSessions.last,
        );
        final sessionEnd = raceSession.dateEnd ??
            (raceSession.dateStart?.add(const Duration(hours: 3)));
        if (sessionEnd != null) {
          return sessionEnd.isAfter(now);
        }
      }
      return (m.dateEnd ?? m.dateStart) != null &&
          (m.dateEnd ?? m.dateStart)!.isAfter(now);
    },
    orElse: () => raceMeetings.last,
  );
});

/// Past (completed) meetings — calculated locally using stored UTC timestamps.
final completedMeetingsProvider = FutureProvider<List<MeetingModel>>((ref) async {
  final meetings = await ref.watch(meetingsProvider.future);
  final now = getAppNow();
  return meetings
      .where((m) =>
          (m.dateEnd ?? m.dateStart) != null &&
          (m.dateEnd ?? m.dateStart)!.isBefore(now))
      .toList();
});
