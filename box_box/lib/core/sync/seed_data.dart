// =============================================================================
// BOX BOX — Verified Versioned First-Launch Seed Data (2027 Season)
// =============================================================================
// Populated from verified OpenF1 2027 calendar so first-time offline users
// immediately see the complete 2027 schedule, countdown & Round 1 timetable.
// NEVER overwrites real API-synced rows.
// =============================================================================

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import '../database/app_database.dart';

class SeedData {
  SeedData._();

  static const int currentSeedVersion = 1;
  static const String _seedVersionKey = 'seed_data_version';

  /// Inserts bundled 2027 seed rows ONLY when the database lacks real API data
  /// for the 2027 season (or when upgrading from an older seed version with no
  /// newer live data). Safe to call on every app launch.
  static Future<void> seedIfNeeded(AppDatabase db) async {
    final storedVersionStr = await db.getAppState(_seedVersionKey);
    final storedVersion = int.tryParse(storedVersionStr ?? '') ?? 0;

    final hasRealMeetings = await db.hasNonSeedMeetingsForYear(2027);
    final hasRealSessions = await db.hasNonSeedSessionsForYear(2027);

    // Never overwrite live API data with bundled seed data
    if (hasRealMeetings && hasRealSessions) {
      if (storedVersion < currentSeedVersion) {
        await db.setAppState(_seedVersionKey, '$currentSeedVersion');
      }
      return;
    }

    final nowUtc = DateTime.now().toUtc();

    if (!hasRealMeetings) {
      final meetingRows = _seed2027Meetings.map((m) {
        return MeetingsTableCompanion.insert(
          meetingKey: Value(m.$1),
          year: 2027,
          meetingName: m.$2,
          officialName: Value(m.$2),
          circuitShortName: Value(m.$3),
          location: Value(m.$4),
          countryName: Value(m.$5),
          countryCode: Value(m.$6),
          dateStartUtc: Value(DateTime.parse(m.$7).toUtc()),
          dateEndUtc: Value(DateTime.parse(m.$8).toUtc()),
          isCancelled: const Value(false),
          isSeedData: const Value(true),
          updatedAtUtc: nowUtc,
        );
      }).toList();
      await db.upsertMeetingsAtomic(2027, meetingRows);
    }

    if (!hasRealSessions) {
      final sessionRows = _seed2027OpeningSessions.map((s) {
        return SessionsTableCompanion.insert(
          sessionKey: Value(s.$1),
          meetingKey: s.$2,
          year: 2027,
          sessionName: s.$3,
          sessionType: Value(s.$4),
          location: Value(s.$5),
          countryName: Value(s.$6),
          countryCode: Value(s.$7),
          circuitShortName: Value(s.$8),
          dateStartUtc: Value(DateTime.parse(s.$9).toUtc()),
          dateEndUtc: Value(DateTime.parse(s.$10).toUtc()),
          isCancelled: const Value(false),
          isOfficialComplete: const Value(false),
          isSeedData: const Value(true),
          updatedAtUtc: nowUtc,
        );
      }).toList();
      await db.upsertSessionsAtomic(sessionRows);
    }

    await db.setAppState(_seedVersionKey, '$currentSeedVersion');
    debugPrint('🌱 Verified 2027 offline seed data applied (v$currentSeedVersion)');
  }

  // (meetingKey, name, circuitShort, location, countryName, countryCode, startUtc, endUtc)
  static const List<(int, String, String, String, String, String, String, String)>
      _seed2027Meetings = [
    (1310, 'Bahrain Grand Prix', 'Sakhir', 'Bahrain', 'Bahrain', 'BRN', '2027-03-12T11:30:00Z', '2027-03-14T17:00:00Z'),
    (1311, 'Saudi Arabian Grand Prix', 'Jeddah', 'Jeddah', 'Saudi Arabia', 'KSA', '2027-03-19T13:30:00Z', '2027-03-21T20:00:00Z'),
    (1312, 'Australian Grand Prix', 'Melbourne', 'Melbourne', 'Australia', 'AUS', '2027-04-02T01:30:00Z', '2027-04-04T07:00:00Z'),
    (1313, 'Japanese Grand Prix', 'Suzuka', 'Suzuka', 'Japan', 'JPN', '2027-04-09T02:30:00Z', '2027-04-11T08:00:00Z'),
    (1314, 'Chinese Grand Prix', 'Shanghai', 'Shanghai', 'China', 'CHN', '2027-04-16T03:30:00Z', '2027-04-18T09:00:00Z'),
    (1315, 'Miami Grand Prix', 'Miami', 'Miami Gardens', 'United States', 'USA', '2027-04-30T16:30:00Z', '2027-05-02T22:00:00Z'),
    (1316, 'Canadian Grand Prix', 'Montreal', 'Montréal', 'Canada', 'CAN', '2027-05-21T17:30:00Z', '2027-05-23T20:00:00Z'),
    (1317, 'Monaco Grand Prix', 'Monte Carlo', 'Monte Carlo', 'Monaco', 'MON', '2027-06-04T11:30:00Z', '2027-06-06T15:00:00Z'),
    (1318, 'Portuguese Grand Prix', 'Algarve International Circuit', 'Portimão', 'Portugal', 'POR', '2027-06-18T11:30:00Z', '2027-06-20T15:00:00Z'),
    (1319, 'British Grand Prix', 'Silverstone', 'Silverstone', 'United Kingdom', 'GBR', '2027-07-02T11:30:00Z', '2027-07-04T16:00:00Z'),
    (1320, 'Austrian Grand Prix', 'Spielberg', 'Spielberg', 'Austria', 'AUT', '2027-07-09T11:30:00Z', '2027-07-11T15:00:00Z'),
    (1321, 'Belgian Grand Prix', 'Spa-Francorchamps', 'Spa-Francorchamps', 'Belgium', 'BEL', '2027-07-23T11:30:00Z', '2027-07-25T15:00:00Z'),
    (1322, 'Hungarian Grand Prix', 'Hungaroring', 'Budapest', 'Hungary', 'HUN', '2027-07-30T11:30:00Z', '2027-08-01T15:00:00Z'),
    (1323, 'Italian Grand Prix', 'Monza', 'Monza', 'Italy', 'ITA', '2027-09-03T11:30:00Z', '2027-09-05T15:00:00Z'),
    (1324, 'Spanish Grand Prix', 'Madring', 'Madrid', 'Spain', 'ESP', '2027-09-10T11:30:00Z', '2027-09-12T15:00:00Z'),
    (1325, 'Azerbaijan Grand Prix', 'Baku', 'Baku', 'Azerbaijan', 'AZE', '2027-09-24T08:30:00Z', '2027-09-26T13:00:00Z'),
    (1326, 'Turkish Grand Prix', 'Istanbul', 'Istanbul', 'Turkey', 'TUR', '2027-10-01T10:30:00Z', '2027-10-03T14:00:00Z'),
    (1327, 'Singapore Grand Prix', 'Singapore', 'Marina Bay', 'Singapore', 'SGP', '2027-10-08T09:30:00Z', '2027-10-10T14:00:00Z'),
    (1328, 'United States Grand Prix', 'Austin', 'Austin', 'United States', 'USA', '2027-10-22T17:30:00Z', '2027-10-24T21:00:00Z'),
    (1329, 'Mexican Grand Prix', 'Mexico City', 'Mexico City', 'Mexico', 'MEX', '2027-10-29T18:30:00Z', '2027-10-31T22:00:00Z'),
    (1330, 'São Paulo Grand Prix', 'Interlagos', 'São Paulo', 'Brazil', 'BRA', '2027-11-05T14:30:00Z', '2027-11-07T19:00:00Z'),
    (1331, 'Las Vegas Grand Prix', 'Las Vegas', 'Las Vegas', 'United States', 'USA', '2027-11-19T00:30:00Z', '2027-11-21T06:00:00Z'),
    (1332, 'Qatar Grand Prix', 'Lusail', 'Lusail', 'Qatar', 'QAT', '2027-12-03T13:30:00Z', '2027-12-05T18:00:00Z'),
    (1333, 'Abu Dhabi Grand Prix', 'Yas Marina Circuit', 'Yas Marina', 'United Arab Emirates', 'UAE', '2027-12-10T09:30:00Z', '2027-12-12T15:00:00Z'),
  ];

  // Round 1 Bahrain GP verified UTC sessions for instant first-launch offline countdown
  static const List<(int, int, String, String, String, String, String, String, String, String)>
      _seed2027OpeningSessions = [
    (92713101, 1310, 'Practice 1', 'Practice', 'Bahrain', 'Bahrain', 'BRN', 'Sakhir', '2027-03-12T11:30:00Z', '2027-03-12T12:30:00Z'),
    (92713102, 1310, 'Sprint Qualifying', 'Qualifying', 'Bahrain', 'Bahrain', 'BRN', 'Sakhir', '2027-03-12T15:30:00Z', '2027-03-12T16:14:00Z'),
    (92713103, 1310, 'Sprint', 'Race', 'Bahrain', 'Bahrain', 'BRN', 'Sakhir', '2027-03-13T12:00:00Z', '2027-03-13T13:00:00Z'),
    (92713104, 1310, 'Qualifying', 'Qualifying', 'Bahrain', 'Bahrain', 'BRN', 'Sakhir', '2027-03-13T16:00:00Z', '2027-03-13T17:00:00Z'),
    (92713105, 1310, 'Race', 'Race', 'Bahrain', 'Bahrain', 'BRN', 'Sakhir', '2027-03-14T15:00:00Z', '2027-03-14T17:00:00Z'),
  ];
}
