import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateProvider;
import '../core/sync/sync_manager.dart';
import '../data/models/interval_model.dart';
import '../data/models/pit_model.dart';
import '../data/models/position_model.dart';
import '../data/models/race_control_model.dart';
import '../data/models/stint_model.dart';
import '../data/models/weather_model.dart';
import 'session_provider.dart';

Duration _pollInterval(bool isLive) =>
    isLive ? const Duration(seconds: 5) : const Duration(seconds: 45);

/// Refresh trigger — wakes polling loops immediately without blanking last-good data.
final pitwallRefreshTriggerProvider = StateProvider<int>((ref) => 0);

Future<void> _waitOrTrigger(Ref ref, Duration duration, int lastTrigger, void Function(int) onTrigger) async {
  final triggerCompleter = Completer<void>();
  final subscription = ref.container.listen(pitwallRefreshTriggerProvider, (_, next) {
    if (next != lastTrigger && !triggerCompleter.isCompleted) {
      onTrigger(next);
      triggerCompleter.complete();
    }
  });
  await Future.any([Future.delayed(duration), triggerCompleter.future]);
  subscription.close();
}

// ---------------------------------------------------------------------------
// Live Positions (Drift-cached fallback + SWR)
// ---------------------------------------------------------------------------
final livePositionsProvider =
    StreamProvider.family<List<PositionModel>, int>((ref, sessionKey) async* {
  final resultsRepo = SyncManager.instance.resultsRepo;
  final isLive = ref.watch(latestSessionProvider).asData?.value?.isLive ?? false;

  var lastTrigger = ref.read(pitwallRefreshTriggerProvider);
  while (true) {
    final result = await resultsRepo.getAndCachePositions(sessionKey, isLive: isLive);
    yield result;
    await _waitOrTrigger(ref, _pollInterval(isLive), lastTrigger, (n) => lastTrigger = n);
  }
});

// ---------------------------------------------------------------------------
// Weather (Drift-cached fallback + SWR)
// ---------------------------------------------------------------------------
final sessionWeatherProvider =
    StreamProvider.family<WeatherModel?, int>((ref, sessionKey) async* {
  final resultsRepo = SyncManager.instance.resultsRepo;
  final isLive = ref.watch(latestSessionProvider).asData?.value?.isLive ?? false;

  var lastTrigger = ref.read(pitwallRefreshTriggerProvider);
  while (true) {
    final result = await resultsRepo.getAndCacheWeather(sessionKey, isLive: isLive);
    yield result;
    await _waitOrTrigger(ref, _pollInterval(isLive), lastTrigger, (n) => lastTrigger = n);
  }
});

// ---------------------------------------------------------------------------
// Race Control (Drift-cached fallback + SWR)
// ---------------------------------------------------------------------------
final raceControlProvider =
    StreamProvider.family<List<RaceControlModel>, int>((ref, sessionKey) async* {
  final resultsRepo = SyncManager.instance.resultsRepo;
  final isLive = ref.watch(latestSessionProvider).asData?.value?.isLive ?? false;

  var lastTrigger = ref.read(pitwallRefreshTriggerProvider);
  while (true) {
    final result = await resultsRepo.getAndCacheRaceControl(sessionKey, isLive: isLive);
    yield result;
    await _waitOrTrigger(ref, _pollInterval(isLive), lastTrigger, (n) => lastTrigger = n);
  }
});

// ---------------------------------------------------------------------------
// Tyre Stints (Drift-cached fallback + SWR)
// ---------------------------------------------------------------------------
final stintsProvider =
    StreamProvider.family<List<StintModel>, int>((ref, sessionKey) async* {
  final resultsRepo = SyncManager.instance.resultsRepo;
  final isLive = ref.watch(latestSessionProvider).asData?.value?.isLive ?? false;

  var lastTrigger = ref.read(pitwallRefreshTriggerProvider);
  while (true) {
    final result = await resultsRepo.getAndCacheStints(sessionKey, isLive: isLive);
    yield result;
    await _waitOrTrigger(ref, _pollInterval(isLive), lastTrigger, (n) => lastTrigger = n);
  }
});

// ---------------------------------------------------------------------------
// Pit Stops (Drift-cached fallback + SWR)
// ---------------------------------------------------------------------------
final pitsProvider =
    StreamProvider.family<List<PitModel>, int>((ref, sessionKey) async* {
  final resultsRepo = SyncManager.instance.resultsRepo;
  final isLive = ref.watch(latestSessionProvider).asData?.value?.isLive ?? false;

  var lastTrigger = ref.read(pitwallRefreshTriggerProvider);
  while (true) {
    final result = await resultsRepo.getAndCachePits(sessionKey, isLive: isLive);
    yield result;
    await _waitOrTrigger(ref, _pollInterval(isLive), lastTrigger, (n) => lastTrigger = n);
  }
});

// ---------------------------------------------------------------------------
// Intervals (Drift-cached fallback + SWR)
// ---------------------------------------------------------------------------
final intervalsProvider =
    StreamProvider.family<List<IntervalModel>, int>((ref, sessionKey) async* {
  final resultsRepo = SyncManager.instance.resultsRepo;
  final isLive = ref.watch(latestSessionProvider).asData?.value?.isLive ?? false;

  var lastTrigger = ref.read(pitwallRefreshTriggerProvider);
  while (true) {
    final result = await resultsRepo.getAndCacheIntervals(sessionKey, isLive: isLive);
    yield result;
    await _waitOrTrigger(ref, _pollInterval(isLive), lastTrigger, (n) => lastTrigger = n);
  }
});
