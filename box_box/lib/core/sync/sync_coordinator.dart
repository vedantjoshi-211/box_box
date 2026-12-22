// =============================================================================
// BOX BOX — Sync Coordinator (Dedup, Concurrency, Backoff, ETag/304)
// =============================================================================
// Guarantees:
//   • Zero duplicate in-flight requests per cacheKey
//   • Bounded concurrency (default max 2 parallel requests) for OpenF1 limits
//   • Exponential backoff with jitter & Retry-After (HTTP 429) respect
//   • Conditional GET (If-None-Match / If-Modified-Since) & 304 handling
//   • Persistent sync metadata (lastSuccess, lastAttempt, failures, ETag)
// =============================================================================

import 'dart:async';
import 'dart:math';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../caching/cache_policy.dart';
import '../database/app_database.dart';

/// Carries conditional HTTP headers + parsed result back to SyncCoordinator.
class ConditionalFetchResult<T> {
  final bool notModified;
  final T? data;
  final String? etag;
  final String? lastModified;

  const ConditionalFetchResult({
    this.notModified = false,
    this.data,
    this.etag,
    this.lastModified,
  });

  factory ConditionalFetchResult.notModified({String? etag, String? lastModified}) =>
      ConditionalFetchResult(
        notModified: true,
        etag: etag,
        lastModified: lastModified,
      );

  factory ConditionalFetchResult.modified(
    T data, {
    String? etag,
    String? lastModified,
  }) =>
      ConditionalFetchResult(
        notModified: false,
        data: data,
        etag: etag,
        lastModified: lastModified,
      );
}

class SyncOutcome {
  final bool skipped;
  final bool succeeded;
  final bool notModified;
  final String? error;
  final int recordCount;

  const SyncOutcome({
    this.skipped = false,
    this.succeeded = false,
    this.notModified = false,
    this.error,
    this.recordCount = 0,
  });
}

class _Semaphore {
  final int maxConcurrent;
  int _active = 0;
  final List<Completer<void>> _queue = [];

  _Semaphore(this.maxConcurrent);

  Future<T> run<T>(Future<T> Function() action) async {
    if (_active >= maxConcurrent) {
      final waiter = Completer<void>();
      _queue.add(waiter);
      await waiter.future;
    }
    _active++;
    try {
      return await action();
    } finally {
      _active--;
      if (_queue.isNotEmpty) {
        _queue.removeAt(0).complete();
      }
    }
  }
}

class SyncCoordinator {
  final AppDatabase db;
  final _Semaphore _semaphore;
  final Map<String, Future<SyncOutcome>> _inFlight = {};
  final Random _random = Random();
  final DateTime Function() _nowUtc;

  SyncCoordinator({
    required this.db,
    int maxConcurrent = 2,
    DateTime Function()? nowUtc,
  })  : _semaphore = _Semaphore(maxConcurrent),
        _nowUtc = nowUtc ?? (() => DateTime.now().toUtc());

  /// Number of currently running deduplicated sync operations (useful for tests).
  int get inFlightCount => _inFlight.length;

  /// Builds conditional request headers from persisted SyncMetadata.
  Future<Map<String, String>> conditionalHeaders(String cacheKey) async {
    final meta = await db.getSyncMeta(cacheKey);
    final headers = <String, String>{};
    if (meta?.etag != null && meta!.etag!.isNotEmpty) {
      headers['If-None-Match'] = meta.etag!;
    }
    if (meta?.lastModified != null && meta!.lastModified!.isNotEmpty) {
      headers['If-Modified-Since'] = meta.lastModified!;
    }
    return headers;
  }

  /// Checks whether [cacheKey] should be refetched right now.
  Future<bool> shouldFetch({
    required String cacheKey,
    required CachePolicy policy,
    required SeasonPhase phase,
    bool force = false,
  }) async {
    final meta = await db.getSyncMeta(cacheKey);
    if (meta == null) return true;

    final now = _nowUtc();

    // Respect backoff window unless user explicitly pulled to refresh
    if (!force &&
        meta.nextAllowedAttemptUtc != null &&
        now.isBefore(meta.nextAllowedAttemptUtc!)) {
      return false;
    }

    final lastSuccess = meta.lastSuccessUtc;
    if (lastSuccess == null) return true;

    final age = now.difference(lastSuccess);
    if (force) {
      // Still enforce a tiny floor on forced refreshes to prevent button-spam storms
      return age >= const Duration(seconds: 5);
    }

    final ttl = CachePolicies.effectiveStaleAfter(policy, phase);
    return age >= ttl;
  }

  /// Runs a deduplicated, rate-limited, backoff-protected sync task for [cacheKey].
  /// Registers the operation synchronously in [_inFlight] BEFORE any `await` so
  /// simultaneous calls in the same microtask always share a single execution.
  Future<SyncOutcome> run({
    required String cacheKey,
    required CachePolicy policy,
    required SeasonPhase phase,
    required int seasonYear,
    bool force = false,
    required Future<ConditionalFetchResult<int>> Function(Map<String, String> headers)
        executeAndPersist,
  }) {
    final existing = _inFlight[cacheKey];
    if (existing != null) {
      return existing;
    }

    final future = _checkAndExecute(
      cacheKey: cacheKey,
      policy: policy,
      phase: phase,
      seasonYear: seasonYear,
      force: force,
      executeAndPersist: executeAndPersist,
    );

    _inFlight[cacheKey] = future;
    future.whenComplete(() => _inFlight.remove(cacheKey));
    return future;
  }

  Future<SyncOutcome> _checkAndExecute({
    required String cacheKey,
    required CachePolicy policy,
    required SeasonPhase phase,
    required int seasonYear,
    required bool force,
    required Future<ConditionalFetchResult<int>> Function(Map<String, String> headers)
        executeAndPersist,
  }) async {
    final needed = await shouldFetch(
      cacheKey: cacheKey,
      policy: policy,
      phase: phase,
      force: force,
    );
    if (!needed) {
      return const SyncOutcome(skipped: true, succeeded: true);
    }

    return _executeWithGuard(
      cacheKey: cacheKey,
      policy: policy,
      seasonYear: seasonYear,
      executeAndPersist: executeAndPersist,
    );
  }

  Future<SyncOutcome> _executeWithGuard({
    required String cacheKey,
    required CachePolicy policy,
    required int seasonYear,
    required Future<ConditionalFetchResult<int>> Function(Map<String, String> headers)
        executeAndPersist,
  }) {
    return _semaphore.run(() async {
      final now = _nowUtc();
      final headers = await conditionalHeaders(cacheKey);

      try {
        final result = await executeAndPersist(headers);
        final meta = await db.getSyncMeta(cacheKey);

        if (result.notModified) {
          await db.markSyncSuccess(
            cacheKey: cacheKey,
            nowUtc: now,
            etag: result.etag ?? meta?.etag,
            lastModified: result.lastModified ?? meta?.lastModified,
            payloadHash: meta?.payloadHash,
            seasonYear: seasonYear,
            recordCount: meta?.recordCount ?? 0,
          );
          return SyncOutcome(
            succeeded: true,
            notModified: true,
            recordCount: meta?.recordCount ?? 0,
          );
        }

        final count = result.data ?? 0;
        await db.markSyncSuccess(
          cacheKey: cacheKey,
          nowUtc: now,
          etag: result.etag,
          lastModified: result.lastModified,
          payloadHash: meta?.payloadHash,
          seasonYear: seasonYear,
          recordCount: count,
        );
        return SyncOutcome(succeeded: true, recordCount: count);
      } catch (e) {
        final meta = await db.getSyncMeta(cacheKey);
        final nextFailureCount = (meta?.consecutiveFailures ?? 0) + 1;
        final backoff = _computeBackoff(nextFailureCount, e);
        final nextAllowed = now.add(backoff);

        await db.markSyncFailure(
          cacheKey: cacheKey,
          nowUtc: now,
          error: e.toString(),
          nextAllowedAttemptUtc: nextAllowed,
        );

        debugPrint(
          '⚠️ Sync failed [$cacheKey] (attempt #$nextFailureCount, '
          'next retry in ${backoff.inSeconds}s): $e',
        );
        return SyncOutcome(succeeded: false, error: e.toString());
      }
    });
  }

  /// Exponential backoff with random jitter, honoring HTTP 429 Retry-After header.
  Duration _computeBackoff(int consecutiveFailures, Object error) {
    if (error is DioException && error.response?.statusCode == 429) {
      final retryAfter = error.response?.headers.value('retry-after');
      final secs = int.tryParse(retryAfter ?? '');
      if (secs != null && secs > 0) {
        return Duration(seconds: secs.clamp(5, 900));
      }
      // Conservative floor on rate limit when header is absent
      return Duration(seconds: 30 + _random.nextInt(15));
    }

    // Cap exponent at 6 -> max base ~128s (never infinite tight retry loop)
    final exp = min(consecutiveFailures, 6);
    final baseSeconds = min(pow(2, exp).toInt() * 2, 300);
    final jitterSeconds = _random.nextInt(max(1, baseSeconds ~/ 4));
    return Duration(seconds: baseSeconds + jitterSeconds);
  }
}
