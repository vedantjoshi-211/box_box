// =============================================================================
// BOX BOX — Centralized Offline-First Repository Layer (Drift + SWR)
// =============================================================================
// Every repository guarantees:
//   • Local SQLite (Drift) is the SINGLE source of truth for UI streams
//   • Stale-While-Revalidate (SWR): cached data emits immediately, remote sync
//     updates Drift asynchronously in the background
//   • API Failure Protection: malformed/empty/error responses NEVER overwrite
//     valid cached rows
//   • Atomic transactions + SHA-256 diff checking avoid redundant writes/rebuilds
// =============================================================================

import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../core/caching/cache_policy.dart';
import '../../core/caching/image_cache_manager.dart';
import '../../core/database/app_database.dart';
import '../../core/network/api_config.dart';
import '../../core/sync/api_validator.dart';
import '../../core/sync/season_config.dart';
import '../../core/sync/sync_coordinator.dart';
import '../../core/utils/time_utils.dart';
import '../../models/news_model.dart';
import '../api/openf1_service.dart';
import '../models/constructor_standing_model.dart';
import '../models/driver_model.dart';
import '../models/driver_standing_model.dart';
import '../models/interval_model.dart';
import '../models/meeting_model.dart';
import '../models/pit_model.dart';
import '../models/position_model.dart';
import '../models/race_control_model.dart';
import '../models/session_model.dart';
import '../models/stint_model.dart';
import '../models/weather_model.dart';

/// Wraps a cached telemetry snapshot with freshness metadata so the UI NEVER
/// labels stale offline data as live timing.
class CachedSnapshot<T> {
  final T data;
  final DateTime? capturedAtUtc;
  final bool isLiveSnapshot;
  final bool isFromCache;

  const CachedSnapshot({
    required this.data,
    this.capturedAtUtc,
    this.isLiveSnapshot = false,
    this.isFromCache = true,
  });
}

// ─── Meetings Repository ─────────────────────────────────────────────────────

class OfflineMeetingsRepository {
  final AppDatabase db;
  final OpenF1Service openF1;
  final SyncCoordinator coordinator;

  OfflineMeetingsRepository(this.db, this.openF1, this.coordinator);

  Stream<List<MeetingModel>> watchMeetings(int year) {
    return db.watchMeetingsForYear(year).map((rows) => rows
        .map((r) => MeetingModel(
              meetingKey: r.meetingKey,
              meetingName: r.meetingName,
              meetingOfficialName: r.officialName,
              location: r.location,
              countryName: r.countryName,
              countryCode: r.countryCode,
              circuitShortName: r.circuitShortName,
              dateStart: r.dateStartUtc?.toUtc(),
              dateEnd: r.dateEndUtc?.toUtc(),
              year: r.year,
            ))
        .toList());
  }

  Future<SyncOutcome> syncYear(
    int year, {
    SeasonPhase phase = SeasonPhase.offSeason,
    bool force = false,
  }) {
    final cacheKey = 'meetings_$year';
    return coordinator.run(
      cacheKey: cacheKey,
      policy: CachePolicies.meetings,
      phase: phase,
      seasonYear: year,
      force: force,
      executeAndPersist: (headers) async {
        final response = await openF1.getRaw(
          'meetings',
          queryParameters: {'year': year},
          headers: headers,
        );
        final etag = response.headers.value('etag');
        final lastMod = response.headers.value('last-modified');

        if (response.statusCode == 304) {
          return ConditionalFetchResult.notModified(etag: etag, lastModified: lastMod);
        }

        final validated = ApiValidator.validateMeetings(response.data);
        if (!validated.isValid) {
          throw Exception(validated.reason ?? 'Invalid meetings response');
        }

        final items = validated.data!;
        final hash = ApiValidator.hashPayload(items);
        final existingMeta = await db.getSyncMeta(cacheKey);
        if (existingMeta?.payloadHash == hash &&
            await db.hasNonSeedMeetingsForYear(year)) {
          return ConditionalFetchResult.notModified(etag: etag, lastModified: lastMod);
        }

        final nowUtc = DateTime.now().toUtc();
        final rows = items.map((j) {
          return MeetingsTableCompanion.insert(
            meetingKey: Value(j['meeting_key'] as int),
            year: (j['year'] as num?)?.toInt() ?? year,
            meetingName: (j['meeting_name'] ?? '').toString(),
            officialName: Value((j['meeting_official_name'] ?? j['meeting_name'] ?? '').toString()),
            circuitShortName: Value((j['circuit_short_name'] ?? '').toString()),
            location: Value((j['location'] ?? '').toString()),
            countryName: Value((j['country_name'] ?? '').toString()),
            countryCode: Value((j['country_code'] ?? '').toString()),
            dateStartUtc: Value(parseToUtc(j['date_start']?.toString())),
            dateEndUtc: Value(parseToUtc(j['date_end']?.toString())),
            isCancelled: Value(j['is_cancelled'] == true),
            isSeedData: const Value(false),
            updatedAtUtc: nowUtc,
          );
        }).toList();

        await db.upsertMeetingsAtomic(year, rows);
        await db.upsertSyncMeta(SyncMetadataTableCompanion.insert(
          cacheKey: cacheKey,
          payloadHash: Value(hash),
          etag: Value(etag),
          lastModified: Value(lastMod),
          lastSuccessUtc: Value(nowUtc),
          lastAttemptUtc: Value(nowUtc),
          seasonYear: Value(year),
          recordCount: Value(rows.length),
        ));
        return ConditionalFetchResult.modified(rows.length, etag: etag, lastModified: lastMod);
      },
    );
  }
}

// ─── Sessions Repository ─────────────────────────────────────────────────────

class OfflineSessionsRepository {
  final AppDatabase db;
  final OpenF1Service openF1;
  final SyncCoordinator coordinator;

  OfflineSessionsRepository(this.db, this.openF1, this.coordinator);

  SessionModel _mapRow(SessionsTableData r) => SessionModel(
        sessionKey: r.sessionKey,
        meetingKey: r.meetingKey,
        sessionName: r.sessionName,
        sessionType: r.sessionType,
        dateStart: r.dateStartUtc?.toUtc(),
        dateEnd: r.dateEndUtc?.toUtc(),
        location: r.location,
        countryName: r.countryName,
        countryCode: r.countryCode,
        circuitShortName: r.circuitShortName,
        year: r.year,
      );

  Stream<List<SessionModel>> watchSessionsForYear(int year) {
    return db.watchSessionsForYear(year).map((rows) => rows.map(_mapRow).toList());
  }

  Stream<List<SessionModel>> watchSessionsForMeeting(int meetingKey) {
    return db.watchSessionsForMeeting(meetingKey).map((rows) => rows.map(_mapRow).toList());
  }

  Future<SyncOutcome> syncYear(
    int year, {
    SeasonPhase phase = SeasonPhase.offSeason,
    bool force = false,
  }) {
    final cacheKey = 'sessions_$year';
    return coordinator.run(
      cacheKey: cacheKey,
      policy: CachePolicies.sessions,
      phase: phase,
      seasonYear: year,
      force: force,
      executeAndPersist: (headers) async {
        final response = await openF1.getRaw(
          'sessions',
          queryParameters: {'year': year},
          headers: headers,
        );
        final etag = response.headers.value('etag');
        final lastMod = response.headers.value('last-modified');

        if (response.statusCode == 304) {
          return ConditionalFetchResult.notModified(etag: etag, lastModified: lastMod);
        }

        final validated = ApiValidator.validateSessions(response.data);
        if (!validated.isValid) {
          throw Exception(validated.reason ?? 'Invalid sessions response');
        }

        final items = validated.data!;
        final hash = ApiValidator.hashPayload(items);
        final existingMeta = await db.getSyncMeta(cacheKey);
        if (existingMeta?.payloadHash == hash &&
            await db.hasNonSeedSessionsForYear(year)) {
          return ConditionalFetchResult.notModified(etag: etag, lastModified: lastMod);
        }

        final nowUtc = DateTime.now().toUtc();
        final rows = items.map((j) {
          final endUtc = parseToUtc(j['date_end']?.toString());
          final cancelled = j['is_cancelled'] == true;
          return SessionsTableCompanion.insert(
            sessionKey: Value(j['session_key'] as int),
            meetingKey: j['meeting_key'] as int,
            year: (j['year'] as num?)?.toInt() ?? year,
            sessionName: (j['session_name'] ?? '').toString(),
            sessionType: Value((j['session_type'] ?? '').toString()),
            location: Value((j['location'] ?? '').toString()),
            countryName: Value((j['country_name'] ?? '').toString()),
            countryCode: Value((j['country_code'] ?? '').toString()),
            circuitShortName: Value((j['circuit_short_name'] ?? '').toString()),
            dateStartUtc: Value(parseToUtc(j['date_start']?.toString())),
            dateEndUtc: Value(endUtc),
            isCancelled: Value(cancelled),
            isOfficialComplete: Value(!cancelled && endUtc != null && endUtc.isBefore(nowUtc)),
            isSeedData: const Value(false),
            updatedAtUtc: nowUtc,
          );
        }).toList();

        await db.upsertSessionsAtomic(rows);
        await db.upsertSyncMeta(SyncMetadataTableCompanion.insert(
          cacheKey: cacheKey,
          payloadHash: Value(hash),
          etag: Value(etag),
          lastModified: Value(lastMod),
          lastSuccessUtc: Value(nowUtc),
          lastAttemptUtc: Value(nowUtc),
          seasonYear: Value(year),
          recordCount: Value(rows.length),
        ));
        return ConditionalFetchResult.modified(rows.length, etag: etag, lastModified: lastMod);
      },
    );
  }
}

// ─── Drivers Repository ──────────────────────────────────────────────────────

class OfflineDriversRepository {
  final AppDatabase db;
  final OpenF1Service openF1;
  final SyncCoordinator coordinator;

  OfflineDriversRepository(this.db, this.openF1, this.coordinator);

  Stream<List<DriverModel>> watchDrivers() {
    return db.watchDrivers().map((rows) => rows
        .map((r) => DriverModel(
              driverNumber: r.driverNumber,
              broadcastName: r.broadcastName,
              fullName: r.fullName,
              nameAcronym: r.nameAcronym,
              teamName: r.teamName,
              teamColour: r.teamColour,
              firstName: r.firstName,
              lastName: r.lastName,
              headshotUrl: r.headshotUrl,
              countryCode: r.countryCode,
            ))
        .toList());
  }

  Future<SyncOutcome> syncLatest(
    int seasonYear, {
    SeasonPhase phase = SeasonPhase.offSeason,
    bool force = false,
  }) {
    final cacheKey = 'drivers_$seasonYear';
    return coordinator.run(
      cacheKey: cacheKey,
      policy: CachePolicies.drivers,
      phase: phase,
      seasonYear: seasonYear,
      force: force,
      executeAndPersist: (headers) async {
        final response = await openF1.getRaw(
          'drivers',
          queryParameters: {'session_key': 'latest'},
          headers: headers,
        );
        final etag = response.headers.value('etag');
        final lastMod = response.headers.value('last-modified');

        if (response.statusCode == 304) {
          return ConditionalFetchResult.notModified(etag: etag, lastModified: lastMod);
        }

        final validated = ApiValidator.validateDrivers(response.data);
        if (!validated.isValid) {
          throw Exception(validated.reason ?? 'Invalid drivers response');
        }

        final items = validated.data!;
        final hash = ApiValidator.hashPayload(items);
        final existingMeta = await db.getSyncMeta(cacheKey);
        if (existingMeta?.payloadHash == hash) {
          return ConditionalFetchResult.notModified(etag: etag, lastModified: lastMod);
        }

        final nowUtc = DateTime.now().toUtc();
        final rows = items.map((j) {
          return DriversTableCompanion.insert(
            driverNumber: Value((j['driver_number'] as num).toInt()),
            seasonYear: seasonYear,
            broadcastName: Value((j['broadcast_name'] ?? '').toString()),
            fullName: (j['full_name'] ?? '').toString(),
            nameAcronym: Value((j['name_acronym'] ?? '').toString()),
            teamName: Value((j['team_name'] ?? '').toString()),
            teamColour: Value((j['team_colour'] ?? '').toString()),
            firstName: Value((j['first_name'] ?? '').toString()),
            lastName: Value((j['last_name'] ?? '').toString()),
            headshotUrl: Value(j['headshot_url']?.toString()),
            countryCode: Value((j['country_code'] ?? '').toString()),
            updatedAtUtc: nowUtc,
          );
        }).toList();

        await db.replaceDriversAtomic(rows);
        await db.upsertSyncMeta(SyncMetadataTableCompanion.insert(
          cacheKey: cacheKey,
          payloadHash: Value(hash),
          etag: Value(etag),
          lastModified: Value(lastMod),
          lastSuccessUtc: Value(nowUtc),
          lastAttemptUtc: Value(nowUtc),
          seasonYear: Value(seasonYear),
          recordCount: Value(rows.length),
        ));

        // Best-effort headshot prefetch (never blocks DB update)
        for (final j in items) {
          final url = j['headshot_url']?.toString();
          if (url != null && url.isNotEmpty) {
            BoxBoxImageCache.prefetchAvatar(url);
          }
        }
        return ConditionalFetchResult.modified(rows.length, etag: etag, lastModified: lastMod);
      },
    );
  }
}

// ─── Standings Repository (Strictly scoped to active season!) ────────────────

class OfflineStandingsRepository {
  final AppDatabase db;
  final OpenF1Service openF1;
  final SyncCoordinator coordinator;

  OfflineStandingsRepository(this.db, this.openF1, this.coordinator);

  String _fmtPts(dynamic raw) {
    final val = double.tryParse(raw?.toString() ?? '') ?? 0.0;
    return val == val.roundToDouble() ? val.toInt().toString() : val.toStringAsFixed(1);
  }

  Stream<List<DriverStandingModel>> watchDriverStandings(int year) {
    return db.watchDriverStandings(year).map((rows) => rows
        .map((r) => DriverStandingModel(
              position: r.position,
              points: r.points,
              wins: r.wins,
              driverId: r.driverId,
              givenName: r.givenName,
              familyName: r.familyName,
              nationality: r.nationality,
              constructorId: r.constructorId,
              constructorName: r.constructorName,
              permanentNumber: r.permanentNumber,
            ))
        .toList());
  }

  Stream<List<ConstructorStandingModel>> watchConstructorStandings(int year) {
    return db.watchConstructorStandings(year).map((rows) => rows
        .map((r) => ConstructorStandingModel(
              position: r.position,
              points: r.points,
              wins: r.wins,
              constructorId: r.constructorId,
              name: r.name,
              nationality: r.nationality,
            ))
        .toList());
  }

  /// Counts race wins strictly from locally cached completed-race position
  /// snapshots (zero extra API requests, 100% offline-safe).
  Future<Map<int, int>> _computeCachedWins(int year) async {
    final sessions = await db.getSessionsForYear(year);
    final now = getAppNow();
    final wins = <int, int>{};
    for (final s in sessions) {
      if (s.isSeedData ||
          s.isCancelled ||
          s.sessionName.toLowerCase().trim() != 'race' ||
          s.dateEndUtc == null ||
          !s.dateEndUtc!.toUtc().isBefore(now)) {
        continue;
      }
      final snap = await db.getSnapshot(s.sessionKey, 'positions');
      if (snap == null) continue;
      try {
        final list = (jsonDecode(snap.payloadJson) as List).cast<Map<String, dynamic>>();
        final latest = <int, PositionModel>{};
        for (final row in list) {
          final p = PositionModel.fromJson(row);
          final ex = latest[p.driverNumber];
          if (ex == null || (p.date?.isAfter(ex.date ?? DateTime(0)) ?? false)) {
            latest[p.driverNumber] = p;
          }
        }
        final winner = latest.values.where((p) => p.position == 1).toList();
        if (winner.isNotEmpty) {
          final num = winner.first.driverNumber;
          wins[num] = (wins[num] ?? 0) + 1;
        }
      } catch (_) {}
    }
    return wins;
  }

  Future<int?> _latestCompletedRaceKey(int year) async {
    final sessions = await db.getSessionsForYear(year);
    final now = getAppNow();
    final completedRaces = sessions.where((s) {
      return !s.isSeedData &&
          !s.isCancelled &&
          s.sessionName.toLowerCase().trim() == 'race' &&
          s.dateStartUtc != null &&
          s.dateStartUtc!.toUtc().isBefore(now);
    }).toList();
    if (completedRaces.isEmpty) return null;
    completedRaces.sort(
      (a, b) => a.dateStartUtc!.compareTo(b.dateStartUtc!),
    );
    return completedRaces.last.sessionKey;
  }

  Future<SyncOutcome> syncDriverStandings(
    int year, {
    SeasonPhase phase = SeasonPhase.offSeason,
    bool force = false,
  }) {
    final cacheKey = 'driver_standings_$year';
    return coordinator.run(
      cacheKey: cacheKey,
      policy: CachePolicies.driverStandings,
      phase: phase,
      seasonYear: year,
      force: force,
      executeAndPersist: (headers) async {
        final sessionKey = await _latestCompletedRaceKey(year);
        final cachedDrivers = await db.getDrivers();
        final nowUtc = DateTime.now().toUtc();

        if (sessionKey == null) {
          // Ensure drivers are loaded before building pre-season 0-PTS grid
          var drivers = cachedDrivers;
          if (drivers.isEmpty) {
            final dResp = await openF1.getRaw('drivers', queryParameters: {'session_key': 'latest'});
            final dValid = ApiValidator.validateDrivers(dResp.data);
            if (!dValid.isValid) {
              throw Exception(dValid.reason ?? 'Drivers unavailable for pre-season standings');
            }
            final dRows = dValid.data!.map((j) {
              return DriversTableCompanion.insert(
                driverNumber: Value((j['driver_number'] as num).toInt()),
                seasonYear: year,
                broadcastName: Value((j['broadcast_name'] ?? '').toString()),
                fullName: (j['full_name'] ?? '').toString(),
                nameAcronym: Value((j['name_acronym'] ?? '').toString()),
                teamName: Value((j['team_name'] ?? '').toString()),
                teamColour: Value((j['team_colour'] ?? '').toString()),
                firstName: Value((j['first_name'] ?? '').toString()),
                lastName: Value((j['last_name'] ?? '').toString()),
                headshotUrl: Value(j['headshot_url']?.toString()),
                countryCode: Value((j['country_code'] ?? '').toString()),
                updatedAtUtc: nowUtc,
              );
            }).toList();
            await db.replaceDriversAtomic(dRows);
            drivers = await db.getDrivers();
          }
          if (drivers.isEmpty) {
            throw Exception('Drivers list empty — retrying later');
          }
          final sorted = List<DriversTableData>.from(drivers)
            ..sort((a, b) {
              final t = a.teamName.compareTo(b.teamName);
              return t != 0 ? t : a.fullName.compareTo(b.fullName);
            });
          final rows = List.generate(sorted.length, (i) {
            final d = sorted[i];
            return DriverStandingsTableCompanion.insert(
              seasonYear: year,
              permanentNumber: d.driverNumber.toString(),
              position: '${i + 1}',
              points: '0',
              wins: const Value('0'),
              driverId: Value(d.nameAcronym.toLowerCase()),
              givenName: Value(d.firstName),
              familyName: Value(d.lastName.isNotEmpty ? d.lastName : d.fullName),
              nationality: Value(d.countryCode),
              constructorId: Value(d.teamName.toLowerCase().replaceAll(' ', '_')),
              constructorName: Value(d.teamName),
              isOfficial: const Value(false),
              updatedAtUtc: nowUtc,
            );
          });
          await db.replaceDriverStandingsAtomic(year, rows);
          return ConditionalFetchResult.modified(rows.length);
        }

        final response = await openF1.getRaw(
          'championship_drivers',
          queryParameters: {'session_key': sessionKey},
          headers: headers,
        );
        final etag = response.headers.value('etag');
        final lastMod = response.headers.value('last-modified');
        if (response.statusCode == 304) {
          return ConditionalFetchResult.notModified(etag: etag, lastModified: lastMod);
        }

        final validated = ApiValidator.validateTelemetryList(
          response.data,
          label: 'championship_drivers',
        );
        if (!validated.isValid) {
          throw Exception(validated.reason ?? 'Invalid driver standings');
        }

        final driverWins = await _computeCachedWins(year);
        final driverMap = {for (final d in cachedDrivers) d.driverNumber: d};
        final rows = <DriverStandingsTableCompanion>[];
        for (final row in validated.data!) {
          final pos = row['position_current'];
          final numRaw = row['driver_number'];
          final num = numRaw is int ? numRaw : int.tryParse('$numRaw');
          if (pos == null || num == null) continue;
          final info = driverMap[num];
          if (info == null) continue;

          rows.add(DriverStandingsTableCompanion.insert(
            seasonYear: year,
            permanentNumber: num.toString(),
            position: pos.toString(),
            points: _fmtPts(row['points_current']),
            wins: Value('${driverWins[num] ?? 0}'),
            driverId: Value(info.nameAcronym.toLowerCase()),
            givenName: Value(info.firstName),
            familyName: Value(info.lastName.isNotEmpty ? info.lastName : info.fullName),
            nationality: Value(info.countryCode),
            constructorId: Value(info.teamName.toLowerCase().replaceAll(' ', '_')),
            constructorName: Value(info.teamName),
            isOfficial: const Value(true),
            updatedAtUtc: nowUtc,
          ));
        }

        if (rows.isEmpty) {
          throw Exception('No mapped driver standings rows — preserving cache');
        }
        await db.replaceDriverStandingsAtomic(year, rows);
        return ConditionalFetchResult.modified(rows.length, etag: etag, lastModified: lastMod);
      },
    );
  }

  Future<SyncOutcome> syncConstructorStandings(
    int year, {
    SeasonPhase phase = SeasonPhase.offSeason,
    bool force = false,
  }) {
    final cacheKey = 'constructor_standings_$year';
    return coordinator.run(
      cacheKey: cacheKey,
      policy: CachePolicies.constructorStandings,
      phase: phase,
      seasonYear: year,
      force: force,
      executeAndPersist: (headers) async {
        final sessionKey = await _latestCompletedRaceKey(year);
        final nowUtc = DateTime.now().toUtc();

        if (sessionKey == null) {
          var cachedDrivers = await db.getDrivers();
          if (cachedDrivers.isEmpty) {
            final dResp = await openF1.getRaw('drivers', queryParameters: {'session_key': 'latest'});
            final dValid = ApiValidator.validateDrivers(dResp.data);
            if (!dValid.isValid) {
              throw Exception(dValid.reason ?? 'Drivers unavailable for constructor standings');
            }
            final dRows = dValid.data!.map((j) {
              return DriversTableCompanion.insert(
                driverNumber: Value((j['driver_number'] as num).toInt()),
                seasonYear: year,
                broadcastName: Value((j['broadcast_name'] ?? '').toString()),
                fullName: (j['full_name'] ?? '').toString(),
                nameAcronym: Value((j['name_acronym'] ?? '').toString()),
                teamName: Value((j['team_name'] ?? '').toString()),
                teamColour: Value((j['team_colour'] ?? '').toString()),
                firstName: Value((j['first_name'] ?? '').toString()),
                lastName: Value((j['last_name'] ?? '').toString()),
                headshotUrl: Value(j['headshot_url']?.toString()),
                countryCode: Value((j['country_code'] ?? '').toString()),
                updatedAtUtc: nowUtc,
              );
            }).toList();
            await db.replaceDriversAtomic(dRows);
            cachedDrivers = await db.getDrivers();
          }
          final teams = cachedDrivers
              .map((d) => d.teamName.trim())
              .where((t) => t.isNotEmpty)
              .toSet()
              .toList()
            ..sort();
          if (teams.isEmpty) {
            throw Exception('Teams list empty — retrying later');
          }
          final rows = List.generate(teams.length, (i) {
            return ConstructorStandingsTableCompanion.insert(
              seasonYear: year,
              constructorId: teams[i].toLowerCase().replaceAll(' ', '_'),
              position: '${i + 1}',
              points: '0',
              wins: const Value('0'),
              name: teams[i],
              nationality: const Value(''),
              isOfficial: const Value(false),
              updatedAtUtc: nowUtc,
            );
          });
          await db.replaceConstructorStandingsAtomic(year, rows);
          return ConditionalFetchResult.modified(rows.length);
        }

        final response = await openF1.getRaw(
          'championship_teams',
          queryParameters: {'session_key': sessionKey},
          headers: headers,
        );
        final etag = response.headers.value('etag');
        final lastMod = response.headers.value('last-modified');
        if (response.statusCode == 304) {
          return ConditionalFetchResult.notModified(etag: etag, lastModified: lastMod);
        }

        final validated = ApiValidator.validateTelemetryList(
          response.data,
          label: 'championship_teams',
        );
        if (!validated.isValid) {
          throw Exception(validated.reason ?? 'Invalid constructor standings');
        }

        final rows = <ConstructorStandingsTableCompanion>[];
        for (final row in validated.data!) {
          final pos = row['position_current'];
          final teamName = (row['team_name'] ?? '').toString().trim();
          if (pos == null || teamName.isEmpty) continue;
          rows.add(ConstructorStandingsTableCompanion.insert(
            seasonYear: year,
            constructorId: teamName.toLowerCase().replaceAll(' ', '_'),
            position: pos.toString(),
            points: _fmtPts(row['points_current']),
            wins: const Value('0'),
            name: teamName,
            nationality: const Value(''),
            isOfficial: const Value(true),
            updatedAtUtc: nowUtc,
          ));
        }

        if (rows.isEmpty) {
          throw Exception('No mapped constructor standings rows — preserving cache');
        }
        await db.replaceConstructorStandingsAtomic(year, rows);
        return ConditionalFetchResult.modified(rows.length, etag: etag, lastModified: lastMod);
      },
    );
  }
}

// ─── News Repository ─────────────────────────────────────────────────────────

class OfflineNewsRepository {
  final AppDatabase db;
  final SyncCoordinator coordinator;

  OfflineNewsRepository(this.db, this.coordinator);

  Stream<List<NewsModel>> watchNews(String? category) {
    return db.watchNews(category: category).map((rows) => rows
        .map((r) => NewsModel(
              id: r.id,
              title: r.title,
              summary: r.summary,
              body: r.body,
              imageUrl: r.imageUrl,
              category: r.category,
              author: r.author,
              createdAt: r.createdAtUtc.toUtc(),
            ))
        .toList());
  }

  Future<SyncOutcome> syncCategory(
    String? category, {
    SeasonPhase phase = SeasonPhase.offSeason,
    bool force = false,
  }) {
    final normalized = (category ?? 'all').toLowerCase().trim();
    final isAll = normalized.isEmpty || normalized == 'all';
    final cacheKey = 'news_${isAll ? 'all' : normalized}';

    return coordinator.run(
      cacheKey: cacheKey,
      policy: CachePolicies.news,
      phase: phase,
      seasonYear: SeasonConfig.activeSeasonYear(),
      force: force,
      executeAndPersist: (headers) async {
        final query = isAll ? '' : '?category=$normalized';
        final url = '${ApiConfig.backendUrl}/api/news/public$query';
        final response = await http
            .get(Uri.parse(url), headers: headers)
            .timeout(const Duration(seconds: 25));

        final etag = response.headers['etag'];
        final lastMod = response.headers['last-modified'];

        if (response.statusCode == 304) {
          return ConditionalFetchResult.notModified(etag: etag, lastModified: lastMod);
        }
        if (response.statusCode == 429) {
          throw DioException(
            requestOptions: RequestOptions(path: url),
            response: Response(
              requestOptions: RequestOptions(path: url),
              statusCode: 429,
              headers: Headers.fromMap({
                if (response.headers['retry-after'] != null)
                  'retry-after': [response.headers['retry-after']!],
              }),
            ),
          );
        }
        if (response.statusCode != 200) {
          throw Exception('News HTTP ${response.statusCode}');
        }

        final decoded = jsonDecode(response.body);
        final validated = ApiValidator.validateNewsArticles(decoded);
        if (!validated.isValid) {
          throw Exception(validated.reason ?? 'Invalid news response');
        }

        final items = validated.data!;
        final hash = ApiValidator.hashPayload(items);
        final existingMeta = await db.getSyncMeta(cacheKey);
        if (existingMeta?.payloadHash == hash) {
          return ConditionalFetchResult.notModified(etag: etag, lastModified: lastMod);
        }

        final nowUtc = DateTime.now().toUtc();
        final rows = items.map((j) {
          final created = DateTime.tryParse(j['createdAt']?.toString() ?? '')?.toUtc() ?? nowUtc;
          return NewsArticlesTableCompanion.insert(
            id: (j['_id'] ?? j['id']).toString(),
            title: (j['title'] ?? 'F1 Update').toString(),
            summary: Value((j['summary'] ?? '').toString()),
            body: Value((j['body'] ?? '').toString()),
            imageUrl: Value(j['imageUrl']?.toString()),
            category: Value((j['category'] ?? 'General').toString()),
            author: Value(j['author']?.toString()),
            createdAtUtc: created,
            updatedAtUtc: nowUtc,
          );
        }).toList();

        await db.upsertNewsAtomic(rows, isFullAllFeed: isAll);
        await db.upsertSyncMeta(SyncMetadataTableCompanion.insert(
          cacheKey: cacheKey,
          payloadHash: Value(hash),
          etag: Value(etag),
          lastModified: Value(lastMod),
          lastSuccessUtc: Value(nowUtc),
          lastAttemptUtc: Value(nowUtc),
          seasonYear: Value(SeasonConfig.activeSeasonYear()),
          recordCount: Value(rows.length),
        ));

        // Best-effort thumbnail prefetch (top 10 stories)
        for (final j in items.take(10)) {
          final img = j['imageUrl']?.toString();
          if (img != null && img.isNotEmpty) {
            BoxBoxImageCache.prefetchMedia(img);
          }
        }
        return ConditionalFetchResult.modified(rows.length, etag: etag, lastModified: lastMod);
      },
    );
  }
}

// ─── Session Telemetry Snapshots Repository ──────────────────────────────────

class OfflineResultsRepository {
  final AppDatabase db;
  final OpenF1Service openF1;
  final SyncCoordinator coordinator;

  OfflineResultsRepository(this.db, this.openF1, this.coordinator);

  Future<void> _saveSnapshot({
    required int sessionKey,
    required String dataType,
    required List<Map<String, dynamic>> rawList,
    required bool isLive,
  }) async {
    final hash = ApiValidator.hashPayload(rawList);
    final existing = await db.getSnapshot(sessionKey, dataType);
    if (existing?.dataHash == hash) return;
    final nowUtc = DateTime.now().toUtc();
    await db.upsertSnapshotAtomic(SessionSnapshotsTableCompanion.insert(
      sessionKey: sessionKey,
      dataType: dataType,
      payloadJson: jsonEncode(rawList),
      dataHash: hash,
      capturedAtUtc: nowUtc,
      isLiveSnapshot: Value(isLive),
      updatedAtUtc: nowUtc,
    ));
  }

  Future<List<PositionModel>> getAndCachePositions(int sessionKey, {required bool isLive}) async {
    try {
      final raw = await openF1.getPositions(queryParameters: {'session_key': sessionKey});
      final v = ApiValidator.validateTelemetryList(raw, label: 'positions');
      if (v.isValid) {
        await _saveSnapshot(sessionKey: sessionKey, dataType: 'positions', rawList: v.data!, isLive: isLive);
        return _collapsePositions(v.data!);
      }
    } catch (e) {
      debugPrint('⚠️ Positions offline fallback [$sessionKey]: $e');
    }
    final snap = await db.getSnapshot(sessionKey, 'positions');
    if (snap == null) return [];
    final list = (jsonDecode(snap.payloadJson) as List).cast<Map<String, dynamic>>();
    return _collapsePositions(list);
  }

  List<PositionModel> _collapsePositions(List<Map<String, dynamic>> raw) {
    final all = raw.map(PositionModel.fromJson).toList();
    final map = <int, PositionModel>{};
    for (final p in all) {
      final ex = map[p.driverNumber];
      if (ex == null || (p.date?.isAfter(ex.date ?? DateTime(0)) ?? false)) {
        map[p.driverNumber] = p;
      }
    }
    final out = map.values.toList()..sort((a, b) => a.position.compareTo(b.position));
    return out;
  }

  Future<WeatherModel?> getAndCacheWeather(int sessionKey, {required bool isLive}) async {
    try {
      final raw = await openF1.getWeather(queryParameters: {'session_key': sessionKey});
      final v = ApiValidator.validateTelemetryList(raw, label: 'weather');
      if (v.isValid) {
        await _saveSnapshot(sessionKey: sessionKey, dataType: 'weather', rawList: v.data!, isLive: isLive);
        return _latestWeather(v.data!);
      }
    } catch (e) {
      debugPrint('⚠️ Weather offline fallback [$sessionKey]: $e');
    }
    final snap = await db.getSnapshot(sessionKey, 'weather');
    if (snap == null) return null;
    final list = (jsonDecode(snap.payloadJson) as List).cast<Map<String, dynamic>>();
    return _latestWeather(list);
  }

  WeatherModel? _latestWeather(List<Map<String, dynamic>> raw) {
    if (raw.isEmpty) return null;
    final all = raw.map(WeatherModel.fromJson).toList()
      ..sort((a, b) => (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0)));
    return all.first;
  }

  Future<List<RaceControlModel>> getAndCacheRaceControl(int sessionKey, {required bool isLive}) async {
    try {
      final raw = await openF1.getRaceControl(queryParameters: {'session_key': sessionKey});
      final v = ApiValidator.validateTelemetryList(raw, label: 'race_control');
      if (v.isValid) {
        await _saveSnapshot(sessionKey: sessionKey, dataType: 'race_control', rawList: v.data!, isLive: isLive);
        final msgs = v.data!.map(RaceControlModel.fromJson).toList()
          ..sort((a, b) => (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0)));
        return msgs.take(50).toList();
      }
    } catch (e) {
      debugPrint('⚠️ Race control offline fallback [$sessionKey]: $e');
    }
    final snap = await db.getSnapshot(sessionKey, 'race_control');
    if (snap == null) return [];
    final list = (jsonDecode(snap.payloadJson) as List).cast<Map<String, dynamic>>();
    final msgs = list.map(RaceControlModel.fromJson).toList()
      ..sort((a, b) => (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0)));
    return msgs.take(50).toList();
  }

  Future<List<StintModel>> getAndCacheStints(int sessionKey, {required bool isLive}) async {
    try {
      final raw = await openF1.getStints(queryParameters: {'session_key': sessionKey});
      final v = ApiValidator.validateTelemetryList(raw, label: 'stints');
      if (v.isValid) {
        await _saveSnapshot(sessionKey: sessionKey, dataType: 'stints', rawList: v.data!, isLive: isLive);
        return v.data!.map(StintModel.fromJson).toList();
      }
    } catch (e) {
      debugPrint('⚠️ Stints offline fallback [$sessionKey]: $e');
    }
    final snap = await db.getSnapshot(sessionKey, 'stints');
    if (snap == null) return [];
    final list = (jsonDecode(snap.payloadJson) as List).cast<Map<String, dynamic>>();
    return list.map(StintModel.fromJson).toList();
  }

  Future<List<PitModel>> getAndCachePits(int sessionKey, {required bool isLive}) async {
    try {
      final raw = await openF1.getPits(queryParameters: {'session_key': sessionKey});
      final v = ApiValidator.validateTelemetryList(raw, label: 'pits');
      if (v.isValid) {
        await _saveSnapshot(sessionKey: sessionKey, dataType: 'pits', rawList: v.data!, isLive: isLive);
        final pits = v.data!.map(PitModel.fromJson).toList()
          ..sort((a, b) => a.lapNumber.compareTo(b.lapNumber));
        return pits;
      }
    } catch (e) {
      debugPrint('⚠️ Pits offline fallback [$sessionKey]: $e');
    }
    final snap = await db.getSnapshot(sessionKey, 'pits');
    if (snap == null) return [];
    final list = (jsonDecode(snap.payloadJson) as List).cast<Map<String, dynamic>>();
    final pits = list.map(PitModel.fromJson).toList()
      ..sort((a, b) => a.lapNumber.compareTo(b.lapNumber));
    return pits;
  }

  Future<List<IntervalModel>> getAndCacheIntervals(int sessionKey, {required bool isLive}) async {
    try {
      final raw = await openF1.getIntervals(queryParameters: {'session_key': sessionKey});
      final v = ApiValidator.validateTelemetryList(raw, label: 'intervals');
      if (v.isValid) {
        await _saveSnapshot(sessionKey: sessionKey, dataType: 'intervals', rawList: v.data!, isLive: isLive);
        return _collapseIntervals(v.data!);
      }
    } catch (e) {
      debugPrint('⚠️ Intervals offline fallback [$sessionKey]: $e');
    }
    final snap = await db.getSnapshot(sessionKey, 'intervals');
    if (snap == null) return [];
    final list = (jsonDecode(snap.payloadJson) as List).cast<Map<String, dynamic>>();
    return _collapseIntervals(list);
  }

  List<IntervalModel> _collapseIntervals(List<Map<String, dynamic>> raw) {
    final all = raw.map(IntervalModel.fromJson).toList();
    final map = <int, IntervalModel>{};
    for (final i in all) {
      final ex = map[i.driverNumber];
      if (ex == null || (i.date?.isAfter(ex.date ?? DateTime(0)) ?? false)) {
        map[i.driverNumber] = i;
      }
    }
    return map.values.toList();
  }
}
