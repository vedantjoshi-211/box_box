// =============================================================================
// BOX BOX — Drift (SQLite) Offline-First Database
// =============================================================================
// Persistent local SQLite database acting as the single source of truth for
// all UI data. Supports reactive .watch() streams, atomic batch transactions,
// WAL mode for crash safety, schema migrations, and in-memory test instances.
// =============================================================================

import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

// ─── Tables ──────────────────────────────────────────────────────────────────

class MeetingsTable extends Table {
  @override
  String get tableName => 'meetings';

  IntColumn get meetingKey => integer()();
  IntColumn get year => integer()();
  TextColumn get meetingName => text()();
  TextColumn get officialName => text().withDefault(const Constant(''))();
  TextColumn get circuitShortName => text().withDefault(const Constant(''))();
  TextColumn get location => text().withDefault(const Constant(''))();
  TextColumn get countryName => text().withDefault(const Constant(''))();
  TextColumn get countryCode => text().withDefault(const Constant(''))();
  DateTimeColumn get dateStartUtc => dateTime().nullable()();
  DateTimeColumn get dateEndUtc => dateTime().nullable()();
  BoolColumn get isCancelled => boolean().withDefault(const Constant(false))();
  BoolColumn get isSeedData => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAtUtc => dateTime()();

  @override
  Set<Column> get primaryKey => {meetingKey};
}

class SessionsTable extends Table {
  @override
  String get tableName => 'sessions';

  IntColumn get sessionKey => integer()();
  IntColumn get meetingKey => integer()();
  IntColumn get year => integer()();
  TextColumn get sessionName => text()();
  TextColumn get sessionType => text().withDefault(const Constant(''))();
  TextColumn get location => text().withDefault(const Constant(''))();
  TextColumn get countryName => text().withDefault(const Constant(''))();
  TextColumn get countryCode => text().withDefault(const Constant(''))();
  TextColumn get circuitShortName => text().withDefault(const Constant(''))();
  DateTimeColumn get dateStartUtc => dateTime().nullable()();
  DateTimeColumn get dateEndUtc => dateTime().nullable()();
  BoolColumn get isCancelled => boolean().withDefault(const Constant(false))();
  BoolColumn get isOfficialComplete => boolean().withDefault(const Constant(false))();
  BoolColumn get isSeedData => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAtUtc => dateTime()();

  @override
  Set<Column> get primaryKey => {sessionKey};
}

class DriversTable extends Table {
  @override
  String get tableName => 'drivers';

  IntColumn get driverNumber => integer()();
  IntColumn get seasonYear => integer()();
  TextColumn get broadcastName => text().withDefault(const Constant(''))();
  TextColumn get fullName => text()();
  TextColumn get nameAcronym => text().withDefault(const Constant(''))();
  TextColumn get teamName => text().withDefault(const Constant(''))();
  TextColumn get teamColour => text().withDefault(const Constant(''))();
  TextColumn get firstName => text().withDefault(const Constant(''))();
  TextColumn get lastName => text().withDefault(const Constant(''))();
  TextColumn get headshotUrl => text().nullable()();
  TextColumn get countryCode => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAtUtc => dateTime()();

  @override
  Set<Column> get primaryKey => {driverNumber};
}

class DriverStandingsTable extends Table {
  @override
  String get tableName => 'driver_standings';

  IntColumn get seasonYear => integer()();
  TextColumn get permanentNumber => text()();
  TextColumn get position => text()();
  TextColumn get points => text()();
  TextColumn get wins => text().withDefault(const Constant('0'))();
  TextColumn get driverId => text().withDefault(const Constant(''))();
  TextColumn get givenName => text().withDefault(const Constant(''))();
  TextColumn get familyName => text().withDefault(const Constant(''))();
  TextColumn get nationality => text().withDefault(const Constant(''))();
  TextColumn get constructorId => text().withDefault(const Constant(''))();
  TextColumn get constructorName => text().withDefault(const Constant(''))();
  BoolColumn get isOfficial => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAtUtc => dateTime()();

  @override
  Set<Column> get primaryKey => {seasonYear, permanentNumber};
}

class ConstructorStandingsTable extends Table {
  @override
  String get tableName => 'constructor_standings';

  IntColumn get seasonYear => integer()();
  TextColumn get constructorId => text()();
  TextColumn get position => text()();
  TextColumn get points => text()();
  TextColumn get wins => text().withDefault(const Constant('0'))();
  TextColumn get name => text()();
  TextColumn get nationality => text().withDefault(const Constant(''))();
  BoolColumn get isOfficial => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAtUtc => dateTime()();

  @override
  Set<Column> get primaryKey => {seasonYear, constructorId};
}

class SessionSnapshotsTable extends Table {
  @override
  String get tableName => 'session_results_snapshots';

  IntColumn get sessionKey => integer()();
  TextColumn get dataType => text()(); // positions | weather | race_control | stints | pits | intervals
  TextColumn get payloadJson => text()();
  TextColumn get dataHash => text()();
  DateTimeColumn get capturedAtUtc => dateTime()();
  BoolColumn get isLiveSnapshot => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAtUtc => dateTime()();

  @override
  Set<Column> get primaryKey => {sessionKey, dataType};
}

class NewsArticlesTable extends Table {
  @override
  String get tableName => 'news_articles';

  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get summary => text().withDefault(const Constant(''))();
  TextColumn get body => text().withDefault(const Constant(''))();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get category => text().withDefault(const Constant('General'))();
  TextColumn get author => text().nullable()();
  DateTimeColumn get createdAtUtc => dateTime()();
  DateTimeColumn get updatedAtUtc => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class SyncMetadataTable extends Table {
  @override
  String get tableName => 'sync_metadata';

  TextColumn get cacheKey => text()();
  TextColumn get etag => text().nullable()();
  TextColumn get lastModified => text().nullable()();
  DateTimeColumn get lastAttemptUtc => dateTime().nullable()();
  DateTimeColumn get lastSuccessUtc => dateTime().nullable()();
  IntColumn get consecutiveFailures => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAllowedAttemptUtc => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();
  TextColumn get payloadHash => text().nullable()();
  IntColumn get seasonYear => integer().nullable()();
  IntColumn get recordCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {cacheKey};
}

class AppStateTable extends Table {
  @override
  String get tableName => 'app_state';

  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAtUtc => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}

// ─── Database ────────────────────────────────────────────────────────────────

@DriftDatabase(tables: [
  MeetingsTable,
  SessionsTable,
  DriversTable,
  DriverStandingsTable,
  ConstructorStandingsTable,
  SessionSnapshotsTable,
  NewsArticlesTable,
  SyncMetadataTable,
  AppStateTable,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase._internal(super.executor);

  static AppDatabase? _instance;

  /// Shared singleton database backed by persistent SQLite file.
  static AppDatabase get instance {
    _instance ??= AppDatabase._internal(_openConnection());
    return _instance!;
  }

  /// Creates an isolated in-memory database (used in unit/integration tests).
  factory AppDatabase.forTesting([QueryExecutor? executor]) {
    return AppDatabase._internal(executor ?? NativeDatabase.memory());
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createIndexes();
        },
        onUpgrade: (m, from, to) async {
          // Schema evolution hooks go here safely without dropping user data.
          // Always use additive ALTER / createTable / createIndex statements.
          debugPrint('🔄 Migrating BOX BOX database from v$from to v$to');
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          // WAL mode allows concurrent reads while background sync writes atomically.
          await customStatement('PRAGMA journal_mode = WAL');
          await customStatement('PRAGMA synchronous = NORMAL');
          if (details.wasCreated) {
            debugPrint('✅ Created BOX BOX SQLite database (v${details.versionNow})');
          }
        },
      );

  Future<void> _createIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_meetings_year ON meetings (year, date_start_utc)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_sessions_meeting ON sessions (meeting_key, date_start_utc)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_sessions_year ON sessions (year, date_start_utc)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_news_category_date ON news_articles (category, created_at_utc DESC)',
    );
  }

  // ─── Meetings DAO ──────────────────────────────────────────────────────────

  Stream<List<MeetingsTableData>> watchMeetingsForYear(int year) {
    return (select(meetingsTable)
          ..where((t) => t.year.equals(year))
          ..orderBy([(t) => OrderingTerm.asc(t.dateStartUtc)]))
        .watch();
  }

  Future<List<MeetingsTableData>> getMeetingsForYear(int year) {
    return (select(meetingsTable)
          ..where((t) => t.year.equals(year))
          ..orderBy([(t) => OrderingTerm.asc(t.dateStartUtc)]))
        .get();
  }

  Future<bool> hasNonSeedMeetingsForYear(int year) async {
    final row = await (select(meetingsTable)
          ..where((t) => t.year.equals(year) & t.isSeedData.equals(false))
          ..limit(1))
        .getSingleOrNull();
    return row != null;
  }

  /// Atomically replaces/upserts meetings for [year] in a single transaction.
  /// Never runs if [rows] is empty (API protection guarantee).
  Future<void> upsertMeetingsAtomic(int year, List<MeetingsTableCompanion> rows) async {
    if (rows.isEmpty) return;
    await transaction(() async {
      await batch((b) {
        b.insertAllOnConflictUpdate(meetingsTable, rows);
      });
    });
  }

  // ─── Sessions DAO ──────────────────────────────────────────────────────────

  Stream<List<SessionsTableData>> watchSessionsForYear(int year) {
    return (select(sessionsTable)
          ..where((t) => t.year.equals(year))
          ..orderBy([(t) => OrderingTerm.asc(t.dateStartUtc)]))
        .watch();
  }

  Future<List<SessionsTableData>> getSessionsForYear(int year) {
    return (select(sessionsTable)
          ..where((t) => t.year.equals(year))
          ..orderBy([(t) => OrderingTerm.asc(t.dateStartUtc)]))
        .get();
  }

  Stream<List<SessionsTableData>> watchSessionsForMeeting(int meetingKey) {
    return (select(sessionsTable)
          ..where((t) => t.meetingKey.equals(meetingKey))
          ..orderBy([(t) => OrderingTerm.asc(t.dateStartUtc)]))
        .watch();
  }

  Future<List<SessionsTableData>> getSessionsForMeeting(int meetingKey) {
    return (select(sessionsTable)
          ..where((t) => t.meetingKey.equals(meetingKey))
          ..orderBy([(t) => OrderingTerm.asc(t.dateStartUtc)]))
        .get();
  }

  Future<bool> hasNonSeedSessionsForYear(int year) async {
    final row = await (select(sessionsTable)
          ..where((t) => t.year.equals(year) & t.isSeedData.equals(false))
          ..limit(1))
        .getSingleOrNull();
    return row != null;
  }

  Future<void> upsertSessionsAtomic(List<SessionsTableCompanion> rows) async {
    if (rows.isEmpty) return;
    await transaction(() async {
      await batch((b) {
        b.insertAllOnConflictUpdate(sessionsTable, rows);
      });
    });
  }

  // ─── Drivers DAO ───────────────────────────────────────────────────────────

  Stream<List<DriversTableData>> watchDrivers() {
    return (select(driversTable)
          ..orderBy([
            (t) => OrderingTerm.asc(t.teamName),
            (t) => OrderingTerm.asc(t.driverNumber),
          ]))
        .watch();
  }

  Future<List<DriversTableData>> getDrivers() {
    return (select(driversTable)
          ..orderBy([
            (t) => OrderingTerm.asc(t.teamName),
            (t) => OrderingTerm.asc(t.driverNumber),
          ]))
        .get();
  }

  Future<void> replaceDriversAtomic(List<DriversTableCompanion> rows) async {
    if (rows.isEmpty) return;
    await transaction(() async {
      await delete(driversTable).go();
      await batch((b) {
        b.insertAllOnConflictUpdate(driversTable, rows);
      });
    });
  }

  // ─── Driver Standings DAO ──────────────────────────────────────────────────

  Stream<List<DriverStandingsTableData>> watchDriverStandings(int year) {
    return (select(driverStandingsTable)
          ..where((t) => t.seasonYear.equals(year)))
        .watch()
        .map((rows) => List<DriverStandingsTableData>.from(rows)
          ..sort((a, b) => (int.tryParse(a.position) ?? 999)
              .compareTo(int.tryParse(b.position) ?? 999)));
  }

  Future<List<DriverStandingsTableData>> getDriverStandings(int year) async {
    final rows = await (select(driverStandingsTable)
          ..where((t) => t.seasonYear.equals(year)))
        .get();
    return List<DriverStandingsTableData>.from(rows)
      ..sort((a, b) => (int.tryParse(a.position) ?? 999)
          .compareTo(int.tryParse(b.position) ?? 999));
  }

  Future<void> replaceDriverStandingsAtomic(
    int year,
    List<DriverStandingsTableCompanion> rows,
  ) async {
    if (rows.isEmpty) return;
    await transaction(() async {
      await (delete(driverStandingsTable)..where((t) => t.seasonYear.equals(year))).go();
      await batch((b) {
        b.insertAllOnConflictUpdate(driverStandingsTable, rows);
      });
    });
  }

  // ─── Constructor Standings DAO ─────────────────────────────────────────────

  Stream<List<ConstructorStandingsTableData>> watchConstructorStandings(int year) {
    return (select(constructorStandingsTable)
          ..where((t) => t.seasonYear.equals(year)))
        .watch()
        .map((rows) => List<ConstructorStandingsTableData>.from(rows)
          ..sort((a, b) => (int.tryParse(a.position) ?? 999)
              .compareTo(int.tryParse(b.position) ?? 999)));
  }

  Future<List<ConstructorStandingsTableData>> getConstructorStandings(int year) async {
    final rows = await (select(constructorStandingsTable)
          ..where((t) => t.seasonYear.equals(year)))
        .get();
    return List<ConstructorStandingsTableData>.from(rows)
      ..sort((a, b) => (int.tryParse(a.position) ?? 999)
          .compareTo(int.tryParse(b.position) ?? 999));
  }

  Future<void> replaceConstructorStandingsAtomic(
    int year,
    List<ConstructorStandingsTableCompanion> rows,
  ) async {
    if (rows.isEmpty) return;
    await transaction(() async {
      await (delete(constructorStandingsTable)..where((t) => t.seasonYear.equals(year))).go();
      await batch((b) {
        b.insertAllOnConflictUpdate(constructorStandingsTable, rows);
      });
    });
  }

  // ─── Session Telemetry Snapshots DAO ───────────────────────────────────────

  Stream<SessionSnapshotsTableData?> watchSnapshot(int sessionKey, String dataType) {
    return (select(sessionSnapshotsTable)
          ..where((t) =>
              t.sessionKey.equals(sessionKey) & t.dataType.equals(dataType)))
        .watchSingleOrNull();
  }

  Future<SessionSnapshotsTableData?> getSnapshot(int sessionKey, String dataType) {
    return (select(sessionSnapshotsTable)
          ..where((t) =>
              t.sessionKey.equals(sessionKey) & t.dataType.equals(dataType)))
        .getSingleOrNull();
  }

  Future<void> upsertSnapshotAtomic(SessionSnapshotsTableCompanion row) async {
    await into(sessionSnapshotsTable).insertOnConflictUpdate(row);
  }

  // ─── News DAO ──────────────────────────────────────────────────────────────

  Stream<List<NewsArticlesTableData>> watchNews({String? category}) {
    final normalized = category?.toLowerCase().trim() ?? 'all';
    final query = select(newsArticlesTable);
    if (normalized.isNotEmpty && normalized != 'all') {
      query.where((t) => t.category.lower().equals(normalized));
    }
    query.orderBy([(t) => OrderingTerm.desc(t.createdAtUtc)]);
    return query.watch();
  }

  Future<List<NewsArticlesTableData>> getNews({String? category}) {
    final normalized = category?.toLowerCase().trim() ?? 'all';
    final query = select(newsArticlesTable);
    if (normalized.isNotEmpty && normalized != 'all') {
      query.where((t) => t.category.lower().equals(normalized));
    }
    query.orderBy([(t) => OrderingTerm.desc(t.createdAtUtc)]);
    return query.get();
  }

  Future<void> upsertNewsAtomic(
    List<NewsArticlesTableCompanion> rows, {
    bool isFullAllFeed = false,
  }) async {
    if (rows.isEmpty) return;
    await transaction(() async {
      await batch((b) {
        b.insertAllOnConflictUpdate(newsArticlesTable, rows);
      });
      // Keep DB tidy by capping stored articles to the 100 most recent.
      if (isFullAllFeed) {
        final existing = await (select(newsArticlesTable)
              ..orderBy([(t) => OrderingTerm.desc(t.createdAtUtc)]))
            .get();
        if (existing.length > 100) {
          final staleIds = existing.skip(100).map((e) => e.id).toList();
          await (delete(newsArticlesTable)..where((t) => t.id.isIn(staleIds))).go();
        }
      }
    });
  }

  // ─── Sync Metadata DAO ─────────────────────────────────────────────────────

  Stream<SyncMetadataTableData?> watchSyncMeta(String cacheKey) {
    return (select(syncMetadataTable)..where((t) => t.cacheKey.equals(cacheKey)))
        .watchSingleOrNull();
  }

  Future<SyncMetadataTableData?> getSyncMeta(String cacheKey) {
    return (select(syncMetadataTable)..where((t) => t.cacheKey.equals(cacheKey)))
        .getSingleOrNull();
  }

  Stream<List<SyncMetadataTableData>> watchAllSyncMeta() {
    return select(syncMetadataTable).watch();
  }

  Future<void> upsertSyncMeta(SyncMetadataTableCompanion row) {
    return into(syncMetadataTable).insertOnConflictUpdate(row);
  }

  Future<void> markSyncSuccess({
    required String cacheKey,
    required DateTime nowUtc,
    String? etag,
    String? lastModified,
    String? payloadHash,
    int? seasonYear,
    int recordCount = 0,
  }) {
    return upsertSyncMeta(SyncMetadataTableCompanion.insert(
      cacheKey: cacheKey,
      etag: Value(etag),
      lastModified: Value(lastModified),
      lastAttemptUtc: Value(nowUtc),
      lastSuccessUtc: Value(nowUtc),
      consecutiveFailures: const Value(0),
      nextAllowedAttemptUtc: const Value(null),
      lastError: const Value(null),
      payloadHash: Value(payloadHash),
      seasonYear: Value(seasonYear),
      recordCount: Value(recordCount),
    ));
  }

  Future<void> markSyncFailure({
    required String cacheKey,
    required DateTime nowUtc,
    required String error,
    required DateTime nextAllowedAttemptUtc,
  }) async {
    final existing = await getSyncMeta(cacheKey);
    final failures = (existing?.consecutiveFailures ?? 0) + 1;
    await upsertSyncMeta(SyncMetadataTableCompanion.insert(
      cacheKey: cacheKey,
      etag: Value(existing?.etag),
      lastModified: Value(existing?.lastModified),
      lastAttemptUtc: Value(nowUtc),
      lastSuccessUtc: Value(existing?.lastSuccessUtc),
      consecutiveFailures: Value(failures),
      nextAllowedAttemptUtc: Value(nextAllowedAttemptUtc),
      lastError: Value(error.length > 240 ? error.substring(0, 240) : error),
      payloadHash: Value(existing?.payloadHash),
      seasonYear: Value(existing?.seasonYear),
      recordCount: Value(existing?.recordCount ?? 0),
    ));
  }

  // ─── App State DAO ─────────────────────────────────────────────────────────

  Future<String?> getAppState(String key) async {
    final row = await (select(appStateTable)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> setAppState(String key, String value) {
    return into(appStateTable).insertOnConflictUpdate(
      AppStateTableCompanion.insert(
        key: key,
        value: value,
        updatedAtUtc: DateTime.now().toUtc(),
      ),
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'box_box_offline.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
