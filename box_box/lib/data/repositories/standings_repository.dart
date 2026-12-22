import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/openf1_service.dart';
import '../models/driver_standing_model.dart';
import '../models/constructor_standing_model.dart';
import '../services/ergast_service.dart';
import '../../core/utils/time_utils.dart';

final ergastServiceProvider = Provider((ref) => ErgastService());

final standingsRepositoryProvider = Provider((ref) {
  return StandingsRepository(
    ref.watch(openF1ServiceProvider),
    ref.watch(ergastServiceProvider),
  );
});

class StandingsRepository {
  final OpenF1Service _openF1;
  final ErgastService _ergast;

  StandingsRepository(this._openF1, this._ergast);

  List<dynamic>? _latestDriversCache;
  DateTime? _latestDriversCachedAt;

  String _fmtPts(dynamic raw) {
    final val = double.tryParse(raw?.toString() ?? '') ?? 0.0;
    return val == val.roundToDouble() ? val.toInt().toString() : val.toStringAsFixed(1);
  }

  Future<List<dynamic>> _getLatestDriversShared() async {
    final now = DateTime.now();
    if (_latestDriversCache != null &&
        _latestDriversCachedAt != null &&
        now.difference(_latestDriversCachedAt!).inMinutes < 5) {
      return _latestDriversCache!;
    }
    final data = await _openF1.getDrivers(queryParameters: {'session_key': 'latest'});
    if (data.isNotEmpty) {
      _latestDriversCache = data;
      _latestDriversCachedAt = now;
    }
    return data;
  }

  /// Finds the latest COMPLETED race session key strictly belonging to [year].
  /// Returns `null` if no race in [year] has started/finished yet (e.g. 2027 pre-season).
  Future<int?> _getLatestCompletedRaceSessionKeyForYear(int year) async {
    final sessions = await _openF1.getSessions(
      queryParameters: {'year': year, 'session_name': 'Race'},
    );
    final now = getAppNow();
    final completed = sessions.where((s) {
      if (s is! Map<String, dynamic>) return false;
      final startRaw = s['date_start']?.toString();
      if (startRaw == null) return false;
      final start = DateTime.tryParse(startRaw)?.toUtc();
      return start != null && start.isBefore(now);
    }).toList();

    if (completed.isEmpty) return null;
    completed.sort((a, b) {
      final da = DateTime.tryParse((a as Map)['date_start']?.toString() ?? '') ?? DateTime(0);
      final db = DateTime.tryParse((b as Map)['date_start']?.toString() ?? '') ?? DateTime(0);
      return da.compareTo(db);
    });
    final lastKey = (completed.last as Map)['session_key'];
    return lastKey is int ? lastKey : int.tryParse('$lastKey');
  }

  /// Builds the pre-season 0-point Driver grid for [year] from the active OpenF1 lineup.
  Future<List<DriverStandingModel>> _buildPreSeasonDriverStandings() async {
    final driversRaw = await _getLatestDriversShared();
    final seen = <int>{};
    final list = <DriverStandingModel>[];

    for (final item in driversRaw) {
      if (item is! Map<String, dynamic>) continue;
      final numRaw = item['driver_number'];
      final num = numRaw is int ? numRaw : int.tryParse('$numRaw');
      if (num == null || seen.contains(num)) continue;
      seen.add(num);

      final firstName = (item['first_name'] ?? '').toString();
      final lastName = (item['last_name'] ?? '').toString();
      final fullName = (item['full_name'] ?? '').toString().trim();
      final parts = fullName.split(' ');
      final given = firstName.isNotEmpty ? firstName : (parts.isNotEmpty ? parts.first : '');
      final family = lastName.isNotEmpty
          ? lastName
          : (parts.length > 1 ? parts.sublist(1).join(' ') : fullName);
      final teamName = (item['team_name'] ?? '').toString();

      list.add(DriverStandingModel(
        position: '1',
        points: '0',
        wins: '0',
        driverId: (item['name_acronym'] ?? num).toString().toLowerCase(),
        givenName: given,
        familyName: family,
        nationality: (item['country_code'] ?? '').toString(),
        constructorId: teamName.toLowerCase().replaceAll(' ', '_'),
        constructorName: teamName,
        permanentNumber: num.toString(),
      ));
    }

    // Sort cleanly by team then driver name, assign sequential display positions
    list.sort((a, b) {
      final t = a.constructorName.compareTo(b.constructorName);
      return t != 0 ? t : a.familyName.compareTo(b.familyName);
    });
    return List.generate(
      list.length,
      (i) => DriverStandingModel(
        position: '${i + 1}',
        points: '0',
        wins: '0',
        driverId: list[i].driverId,
        givenName: list[i].givenName,
        familyName: list[i].familyName,
        nationality: list[i].nationality,
        constructorId: list[i].constructorId,
        constructorName: list[i].constructorName,
        permanentNumber: list[i].permanentNumber,
      ),
    );
  }

  /// Builds the pre-season 0-point Constructor grid from the active OpenF1 lineup.
  Future<List<ConstructorStandingModel>> _buildPreSeasonConstructorStandings() async {
    final driversRaw = await _getLatestDriversShared();
    final teams = <String>{};
    for (final item in driversRaw) {
      if (item is! Map<String, dynamic>) continue;
      final t = (item['team_name'] ?? '').toString().trim();
      if (t.isNotEmpty) teams.add(t);
    }
    final sorted = teams.toList()..sort();
    return List.generate(
      sorted.length,
      (i) => ConstructorStandingModel(
        position: '${i + 1}',
        points: '0',
        wins: '0',
        constructorId: sorted[i].toLowerCase().replaceAll(' ', '_'),
        name: sorted[i],
        nationality: '',
      ),
    );
  }

  /// Fetches STRICTLY [year]'s Driver Standings.
  /// If [year] hasn't raced yet (e.g. 2027 pre-season), returns the active
  /// driver lineup at `0 PTS` instead of leaking last year's finished points!
  Future<List<DriverStandingModel>> getDriverStandings({int? year}) async {
    final targetYear = year ?? getActiveSeasonYear();
    try {
      final sessionKey = await _getLatestCompletedRaceSessionKeyForYear(targetYear);
      if (sessionKey == null) {
        return _buildPreSeasonDriverStandings();
      }

      final champRaw = await _openF1.getChampionshipDrivers(
        queryParameters: {'session_key': sessionKey},
      );
      final driversRaw = await _getLatestDriversShared();

      if (champRaw.isNotEmpty) {
        final driverMap = <int, Map<String, dynamic>>{};
        for (final item in driversRaw) {
          if (item is Map<String, dynamic>) {
            final num = item['driver_number'];
            if (num is int) driverMap[num] = item;
          }
        }

        final parsed = <DriverStandingModel>[];
        for (final row in champRaw) {
          if (row is! Map<String, dynamic>) continue;
          final pos = row['position_current'];
          final driverNum = row['driver_number'];
          if (pos == null || driverNum == null) continue;

          final info = driverMap[driverNum is int ? driverNum : int.tryParse('$driverNum')];
          if (info == null) continue;

          final firstName = (info['first_name'] ?? '').toString();
          final lastName = (info['last_name'] ?? '').toString();
          final fullName = (info['full_name'] ?? '').toString().trim();
          final parts = fullName.split(' ');
          final given = firstName.isNotEmpty ? firstName : (parts.isNotEmpty ? parts.first : '');
          final family = lastName.isNotEmpty
              ? lastName
              : (parts.length > 1 ? parts.sublist(1).join(' ') : fullName);
          final teamName = (info['team_name'] ?? '').toString();

          parsed.add(DriverStandingModel(
            position: pos.toString(),
            points: _fmtPts(row['points_current']),
            wins: '0',
            driverId: (info['name_acronym'] ?? driverNum).toString().toLowerCase(),
            givenName: given,
            familyName: family,
            nationality: (info['country_code'] ?? '').toString(),
            constructorId: teamName.toLowerCase().replaceAll(' ', '_'),
            constructorName: teamName,
            permanentNumber: driverNum.toString(),
          ));
        }

        parsed.sort((a, b) =>
            (int.tryParse(a.position) ?? 999).compareTo(int.tryParse(b.position) ?? 999));

        if (parsed.isNotEmpty) return parsed;
      }

      return _buildPreSeasonDriverStandings();
    } catch (e) {
      debugPrint('⚠️ OpenF1 driver standings error for $targetYear: $e');
      try {
        final raw = await _ergast.getDriverStandings(year: targetYear);
        if (raw.isNotEmpty) {
          return raw
              .map((j) => DriverStandingModel.fromJson(j as Map<String, dynamic>))
              .toList();
        }
      } catch (_) {}
      return _buildPreSeasonDriverStandings();
    }
  }

  /// Fetches STRICTLY [year]'s Constructor Standings.
  /// If [year] hasn't raced yet (e.g. 2027 pre-season), returns the active
  /// teams at `0 PTS` instead of leaking last year's finished points!
  Future<List<ConstructorStandingModel>> getConstructorStandings({int? year}) async {
    final targetYear = year ?? getActiveSeasonYear();
    try {
      final sessionKey = await _getLatestCompletedRaceSessionKeyForYear(targetYear);
      if (sessionKey == null) {
        return _buildPreSeasonConstructorStandings();
      }

      final champRaw = await _openF1.getChampionshipTeams(
        queryParameters: {'session_key': sessionKey},
      );

      if (champRaw.isNotEmpty) {
        final parsed = <ConstructorStandingModel>[];
        for (final row in champRaw) {
          if (row is! Map<String, dynamic>) continue;
          final pos = row['position_current'];
          final teamName = (row['team_name'] ?? '').toString().trim();
          if (pos == null || teamName.isEmpty) continue;

          parsed.add(ConstructorStandingModel(
            position: pos.toString(),
            points: _fmtPts(row['points_current']),
            wins: '0',
            constructorId: teamName.toLowerCase().replaceAll(' ', '_'),
            name: teamName,
            nationality: '',
          ));
        }

        parsed.sort((a, b) =>
            (int.tryParse(a.position) ?? 999).compareTo(int.tryParse(b.position) ?? 999));

        if (parsed.isNotEmpty) return parsed;
      }

      return _buildPreSeasonConstructorStandings();
    } catch (e) {
      debugPrint('⚠️ OpenF1 constructor standings error for $targetYear: $e');
      try {
        final raw = await _ergast.getConstructorStandings(year: targetYear);
        if (raw.isNotEmpty) {
          return raw
              .map((j) => ConstructorStandingModel.fromJson(j as Map<String, dynamic>))
              .toList();
        }
      } catch (_) {}
      return _buildPreSeasonConstructorStandings();
    }
  }
}
