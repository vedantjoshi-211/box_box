import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/sync/sync_manager.dart';
import '../core/utils/time_utils.dart';
import '../data/models/constructor_standing_model.dart';
import '../data/models/driver_standing_model.dart';

/// Reactive SWR stream of active-season Driver Standings (Drift SQLite SSoT).
/// Emits cached rows immediately; auto-switches from 0-PTS pre-season grid to
/// official live championship points as soon as Round 1 completes.
final driverStandingsProvider = StreamProvider<List<DriverStandingModel>>((ref) {
  final manager = SyncManager.instance;
  final activeYear = getActiveSeasonYear();

  unawaited(
    manager.standingsRepo.syncDriverStandings(activeYear, phase: manager.currentPhase),
  );
  return manager.standingsRepo.watchDriverStandings(activeYear);
});

/// Reactive SWR stream of active-season Constructor Standings (Drift SQLite SSoT).
final constructorStandingsProvider =
    StreamProvider<List<ConstructorStandingModel>>((ref) {
  final manager = SyncManager.instance;
  final activeYear = getActiveSeasonYear();

  unawaited(
    manager.standingsRepo
        .syncConstructorStandings(activeYear, phase: manager.currentPhase),
  );
  return manager.standingsRepo.watchConstructorStandings(activeYear);
});
