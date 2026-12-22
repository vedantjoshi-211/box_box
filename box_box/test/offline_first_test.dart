import 'dart:async';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:box_box/core/caching/cache_policy.dart';
import 'package:box_box/core/database/app_database.dart';
import 'package:box_box/core/sync/api_validator.dart';
import 'package:box_box/core/sync/season_config.dart';
import 'package:box_box/core/sync/seed_data.dart';
import 'package:box_box/core/sync/sync_coordinator.dart';

void main() {
  late AppDatabase db;
  late SyncCoordinator coordinator;

  setUp(() {
    db = AppDatabase.forTesting();
    coordinator = SyncCoordinator(
      db: db,
      maxConcurrent: 2,
      nowUtc: () => DateTime.utc(2026, 12, 22, 10, 0),
    );
    SeasonConfig.setOverrideSeason(null);
  });

  tearDown(() async {
    await db.close();
  });

  group('SeedData & First-Launch Offline Experience', () {
    test('seeds all 24 verified 2027 meetings and Round 1 sessions offline', () async {
      await SeedData.seedIfNeeded(db);

      final meetings = await db.getMeetingsForYear(2027);
      final sessions = await db.getSessionsForMeeting(1310);

      expect(meetings.length, 24);
      expect(meetings.first.meetingName, 'Bahrain Grand Prix');
      expect(meetings.last.meetingName, 'Abu Dhabi Grand Prix');
      expect(meetings.every((m) => m.isSeedData), isTrue);
      expect(sessions.length, 5);
    });

    test('never overwrites live API data with older bundled seed data', () async {
      final now = DateTime.utc(2026, 12, 22);
      await db.upsertMeetingsAtomic(2027, [
        MeetingsTableCompanion.insert(
          meetingKey: const Value(1310),
          year: 2027,
          meetingName: 'Bahrain GP Live Updated',
          isSeedData: const Value(false),
          updatedAtUtc: now,
        ),
      ]);
      await db.upsertSessionsAtomic([
        SessionsTableCompanion.insert(
          sessionKey: const Value(92713105),
          meetingKey: 1310,
          year: 2027,
          sessionName: 'Race',
          isSeedData: const Value(false),
          updatedAtUtc: now,
        ),
      ]);

      await SeedData.seedIfNeeded(db);

      final meetings = await db.getMeetingsForYear(2027);
      expect(meetings.length, 1);
      expect(meetings.first.meetingName, 'Bahrain GP Live Updated');
      expect(meetings.first.isSeedData, isFalse);
    });
  });

  group('ApiValidator (Cache Corruption Protection)', () {
    test('rejects empty, malformed, and partial meeting responses', () {
      expect(ApiValidator.validateMeetings([]).isValid, isFalse);
      expect(ApiValidator.validateMeetings({'error': 'down'}).isValid, isFalse);
      expect(
        ApiValidator.validateMeetings([
          {'meeting_key': -1, 'meeting_name': '', 'year': 2027},
          {'meeting_key': 'bad'},
        ]).isValid,
        isFalse,
      );
      final ok = ApiValidator.validateMeetings([
        {
          'meeting_key': 1310,
          'meeting_name': 'Bahrain Grand Prix',
          'year': 2027,
          'date_start': '2027-03-12T11:30:00Z',
        },
      ]);
      expect(ok.isValid, isTrue);
      expect(ok.data!.length, 1);
    });

    test('rejects incomplete driver lists (<10 drivers)', () {
      final partial = List.generate(
        5,
        (i) => {'driver_number': i + 1, 'full_name': 'Driver $i'},
      );
      expect(ApiValidator.validateDrivers(partial).isValid, isFalse);

      final full = List.generate(
        22,
        (i) => {'driver_number': i + 1, 'full_name': 'Driver $i'},
      );
      expect(ApiValidator.validateDrivers(full).isValid, isTrue);
    });

    test('validates news articles payload and filters malformed entries', () {
      expect(ApiValidator.validateNewsArticles({'articles': []}).isValid, isFalse);
      final res = ApiValidator.validateNewsArticles({
        'articles': [
          {'_id': '1', 'title': 'Valid Story', 'category': 'Technical'},
          {'_id': '', 'title': 'Missing ID'},
          {'title': 'Missing Both'},
        ],
      });
      expect(res.isValid, isTrue);
      expect(res.data!.length, 1);
      expect(res.data!.first['_id'], '1');
    });
  });

  group('Drift Persistence & Atomic Transactions', () {
    test('preserves valid cached meetings when attempting empty upsert', () async {
      await SeedData.seedIfNeeded(db);
      final before = await db.getMeetingsForYear(2027);

      await db.upsertMeetingsAtomic(2027, []);
      final after = await db.getMeetingsForYear(2027);

      expect(after.length, before.length);
    });

    test('reactive news watch emits updates & enforces category filtering', () async {
      final stream = db.watchNews(category: 'Technical');
      final emitted = <List<NewsArticlesTableData>>[];
      final sub = stream.listen(emitted.add);

      await Future.delayed(const Duration(milliseconds: 50));
      await db.upsertNewsAtomic([
        NewsArticlesTableCompanion.insert(
          id: 'n1',
          title: 'Floor Update',
          category: const Value('Technical'),
          createdAtUtc: DateTime.utc(2026, 12, 22),
          updatedAtUtc: DateTime.utc(2026, 12, 22),
        ),
        NewsArticlesTableCompanion.insert(
          id: 'n2',
          title: 'Race Preview',
          category: const Value('Race'),
          createdAtUtc: DateTime.utc(2026, 12, 22),
          updatedAtUtc: DateTime.utc(2026, 12, 22),
        ),
      ]);
      await Future.delayed(const Duration(milliseconds: 80));

      expect(emitted.last.length, 1);
      expect(emitted.last.first.id, 'n1');
      await sub.cancel();
    });
  });

  group('SyncCoordinator (Dedup, Backoff, Rate-Limit, ETag)', () {
    test('deduplicates concurrent in-flight requests for the same key', () async {
      int networkCalls = 0;
      final completer = Completer<void>();

      final f1 = coordinator.run(
        cacheKey: 'meetings_2027',
        policy: CachePolicies.meetings,
        phase: SeasonPhase.offSeason,
        seasonYear: 2027,
        executeAndPersist: (_) async {
          networkCalls++;
          await completer.future;
          return ConditionalFetchResult.modified(24, etag: '"v1"');
        },
      );
      final f2 = coordinator.run(
        cacheKey: 'meetings_2027',
        policy: CachePolicies.meetings,
        phase: SeasonPhase.offSeason,
        seasonYear: 2027,
        executeAndPersist: (_) async {
          networkCalls++;
          return ConditionalFetchResult.modified(24, etag: '"v1"');
        },
      );

      await Future.delayed(const Duration(milliseconds: 30));
      expect(coordinator.inFlightCount, 1);
      completer.complete();
      final results = await Future.wait([f1, f2]);

      expect(networkCalls, 1);
      expect(results.every((r) => r.succeeded), isTrue);

      final meta = await db.getSyncMeta('meetings_2027');
      expect(meta?.etag, '"v1"');
      expect(meta?.recordCount, 24);
      expect(meta?.consecutiveFailures, 0);
    });

    test('honors HTTP 429 Retry-After backoff and skips tight retries', () async {
      final outcome = await coordinator.run(
        cacheKey: 'standings_2027',
        policy: CachePolicies.driverStandings,
        phase: SeasonPhase.offSeason,
        seasonYear: 2027,
        executeAndPersist: (_) async {
          throw DioException(
            requestOptions: RequestOptions(path: '/championship_drivers'),
            response: Response(
              requestOptions: RequestOptions(path: '/championship_drivers'),
              statusCode: 429,
              headers: Headers.fromMap({
                'retry-after': ['60'],
              }),
            ),
          );
        },
      );

      expect(outcome.succeeded, isFalse);
      final meta = await db.getSyncMeta('standings_2027');
      expect(meta?.consecutiveFailures, 1);
      expect(meta?.nextAllowedAttemptUtc, isNotNull);

      final shouldRetryNow = await coordinator.shouldFetch(
        cacheKey: 'standings_2027',
        policy: CachePolicies.driverStandings,
        phase: SeasonPhase.offSeason,
      );
      expect(shouldRetryNow, isFalse);
    });

    test('handles 304 Not Modified while preserving metadata & ETag', () async {
      await db.markSyncSuccess(
        cacheKey: 'news_all',
        nowUtc: DateTime.utc(2026, 12, 20),
        etag: '"abc123"',
        recordCount: 12,
      );

      String? sentIfNoneMatch;
      final out = await coordinator.run(
        cacheKey: 'news_all',
        policy: CachePolicies.news,
        phase: SeasonPhase.offSeason,
        seasonYear: 2027,
        executeAndPersist: (headers) async {
          sentIfNoneMatch = headers['If-None-Match'];
          return ConditionalFetchResult.notModified(etag: '"abc123"');
        },
      );

      expect(sentIfNoneMatch, '"abc123"');
      expect(out.succeeded, isTrue);
      expect(out.notModified, isTrue);
      final meta = await db.getSyncMeta('news_all');
      expect(meta?.recordCount, 12);
    });
  });

  group('SeasonConfig (Configurable + Auto Rollover)', () {
    test('defaults to 2027 in late Dec 2026 and auto-rolls to 2028 in Dec 2027', () {
      expect(
        SeasonConfig.activeSeasonYear(nowUtc: DateTime.utc(2026, 12, 22)),
        2027,
      );
      expect(
        SeasonConfig.activeSeasonYear(nowUtc: DateTime.utc(2027, 6, 1)),
        2027,
      );
      expect(
        SeasonConfig.activeSeasonYear(nowUtc: DateTime.utc(2027, 12, 20)),
        2028,
      );
    });

    test('supports explicit runtime override', () {
      SeasonConfig.setOverrideSeason(2029);
      expect(SeasonConfig.activeSeasonYear(), 2029);
    });
  });
}
