import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/sync/sync_manager.dart';
import '../core/utils/time_utils.dart';
import '../data/models/driver_model.dart';

/// Reactive SWR stream of active F1 drivers (Drift SQLite SSoT).
final latestDriversProvider = StreamProvider<List<DriverModel>>((ref) {
  final manager = SyncManager.instance;
  final activeYear = getActiveSeasonYear();

  unawaited(manager.driversRepo.syncLatest(activeYear, phase: manager.currentPhase));
  return manager.driversRepo.watchDrivers();
});
