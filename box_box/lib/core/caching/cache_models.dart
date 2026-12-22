// =============================================================================
// BOX BOX — Cache Models (Hive Adapters)
// =============================================================================
// Auto-generated adapters for offline caching of API responses
// Run `flutter packages pub run build_runner build` after changes
// =============================================================================

import 'package:hive/hive.dart';

part 'cache_models.g.dart';

@HiveType(typeId: 0)
class CachedMeeting extends HiveObject {
  @HiveField(0)
  final int meetingKey;

  @HiveField(1)
  final String meetingName;

  @HiveField(2)
  final String circuitShortName;

  @HiveField(3)
  final String location;

  @HiveField(4)
  final String countryCode;

  @HiveField(5)
  final String countryName;

  @HiveField(6)
  final DateTime? dateStart;

  @HiveField(7)
  final DateTime? dateEnd;

  @HiveField(8)
  final int year;

  @HiveField(9)
  final DateTime cachedAt;

  CachedMeeting({
    required this.meetingKey,
    required this.meetingName,
    required this.circuitShortName,
    required this.location,
    required this.countryCode,
    required this.countryName,
    this.dateStart,
    this.dateEnd,
    required this.year,
    required this.cachedAt,
  });

  factory CachedMeeting.fromJson(Map<String, dynamic> json) {
    return CachedMeeting(
      meetingKey: json['meeting_key'] ?? 0,
      meetingName: json['meeting_name'] ?? '',
      circuitShortName: json['circuit_short_name'] ?? '',
      location: json['location'] ?? '',
      countryCode: json['country_code'] ?? '',
      countryName: json['country_name'] ?? '',
      dateStart: json['date_start'] != null ? DateTime.parse(json['date_start']) : null,
      dateEnd: json['date_end'] != null ? DateTime.parse(json['date_end']) : null,
      year: json['year'] ?? 0,
      cachedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'meeting_key': meetingKey,
    'meeting_name': meetingName,
    'circuit_short_name': circuitShortName,
    'location': location,
    'country_code': countryCode,
    'country_name': countryName,
    'date_start': dateStart?.toIso8601String(),
    'date_end': dateEnd?.toIso8601String(),
    'year': year,
  };
}

@HiveType(typeId: 1)
class CachedSession extends HiveObject {
  @HiveField(0)
  final int sessionKey;

  @HiveField(1)
  final int meetingKey;

  @HiveField(2)
  final String sessionName;

  @HiveField(3)
  final String sessionType;

  @HiveField(4)
  final String location;

  @HiveField(5)
  final String countryName;

  @HiveField(6)
  final String countryCode;

  @HiveField(7)
  final String circuitShortName;

  @HiveField(8)
  final DateTime? dateStart;

  @HiveField(9)
  final DateTime? dateEnd;

  @HiveField(10)
  final int year;

  @HiveField(11)
  final DateTime cachedAt;

  CachedSession({
    required this.sessionKey,
    required this.meetingKey,
    required this.sessionName,
    required this.sessionType,
    required this.location,
    required this.countryName,
    required this.countryCode,
    required this.circuitShortName,
    this.dateStart,
    this.dateEnd,
    required this.year,
    required this.cachedAt,
  });

  factory CachedSession.fromJson(Map<String, dynamic> json) {
    return CachedSession(
      sessionKey: json['session_key'] ?? 0,
      meetingKey: json['meeting_key'] ?? 0,
      sessionName: json['session_name'] ?? '',
      sessionType: json['session_type'] ?? '',
      location: json['location'] ?? '',
      countryName: json['country_name'] ?? '',
      countryCode: json['country_code'] ?? '',
      circuitShortName: json['circuit_short_name'] ?? '',
      dateStart: json['date_start'] != null ? DateTime.parse(json['date_start']) : null,
      dateEnd: json['date_end'] != null ? DateTime.parse(json['date_end']) : null,
      year: json['year'] ?? 0,
      cachedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'session_key': sessionKey,
    'meeting_key': meetingKey,
    'session_name': sessionName,
    'session_type': sessionType,
    'location': location,
    'country_name': countryName,
    'country_code': countryCode,
    'circuit_short_name': circuitShortName,
    'date_start': dateStart?.toIso8601String(),
    'date_end': dateEnd?.toIso8601String(),
    'year': year,
  };
}

@HiveType(typeId: 2)
class CachedDriverStanding extends HiveObject {
  @HiveField(0)
  final String position;

  @HiveField(1)
  final String givenName;

  @HiveField(2)
  final String familyName;

  @HiveField(3)
  final String constructorId;

  @HiveField(4)
  final String constructorName;

  @HiveField(5)
  final String points;

  @HiveField(6)
  final String wins;

  @HiveField(7)
  final String nationality;

  @HiveField(8)
  final String permanentNumber;

  @HiveField(9)
  final DateTime cachedAt;

  CachedDriverStanding({
    required this.position,
    required this.givenName,
    required this.familyName,
    required this.constructorId,
    required this.constructorName,
    required this.points,
    required this.wins,
    required this.nationality,
    required this.permanentNumber,
    required this.cachedAt,
  });

  factory CachedDriverStanding.fromJson(Map<String, dynamic> json) {
    return CachedDriverStanding(
      position: json['position']?.toString() ?? '',
      givenName: (json['given_name'] ?? json['givenName'] ?? '').toString(),
      familyName: (json['family_name'] ?? json['familyName'] ?? '').toString(),
      constructorId: (json['constructor_id'] ?? json['constructorId'] ?? '').toString(),
      constructorName: (json['constructor_name'] ?? json['constructorName'] ?? '').toString(),
      points: json['points']?.toString() ?? '',
      wins: json['wins']?.toString() ?? '',
      nationality: (json['nationality'] ?? '').toString(),
      permanentNumber: (json['permanent_number'] ?? json['permanentNumber'] ?? '').toString(),
      cachedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'position': position,
    'given_name': givenName,
    'family_name': familyName,
    'constructor_id': constructorId,
    'constructor_name': constructorName,
    'points': points,
    'wins': wins,
    'nationality': nationality,
    'permanent_number': permanentNumber,
  };
}

@HiveType(typeId: 3)
class CachedConstructorStanding extends HiveObject {
  @HiveField(0)
  final String position;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String constructorId;

  @HiveField(3)
  final String points;

  @HiveField(4)
  final String wins;

  @HiveField(5)
  final String nationality;

  @HiveField(6)
  final DateTime cachedAt;

  CachedConstructorStanding({
    required this.position,
    required this.name,
    required this.constructorId,
    required this.points,
    required this.wins,
    required this.nationality,
    required this.cachedAt,
  });

  factory CachedConstructorStanding.fromJson(Map<String, dynamic> json) {
    return CachedConstructorStanding(
      position: json['position']?.toString() ?? '',
      name: (json['name'] ?? '').toString(),
      constructorId: (json['constructor_id'] ?? json['constructorId'] ?? '').toString(),
      points: json['points']?.toString() ?? '',
      wins: json['wins']?.toString() ?? '',
      nationality: (json['nationality'] ?? '').toString(),
      cachedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'position': position,
    'name': name,
    'constructor_id': constructorId,
    'points': points,
    'wins': wins,
    'nationality': nationality,
  };
}

@HiveType(typeId: 4)
class CachedNewsArticle extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String summary;

  @HiveField(3)
  final String body;

  @HiveField(4)
  final String? imageUrl;

  @HiveField(5)
  final String category;

  @HiveField(6)
  final String? author;

  @HiveField(7)
  final DateTime createdAt;

  @HiveField(8)
  final DateTime cachedAt;

  CachedNewsArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.body,
    this.imageUrl,
    required this.category,
    this.author,
    required this.createdAt,
    required this.cachedAt,
  });

  factory CachedNewsArticle.fromJson(Map<String, dynamic> json) {
    return CachedNewsArticle(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? '',
      summary: json['summary'] ?? '',
      body: json['body'] ?? '',
      imageUrl: json['imageUrl'],
      category: json['category'] ?? 'General',
      author: json['author'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt']) ?? DateTime.now()
          : DateTime.now(),
      cachedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'summary': summary,
    'body': body,
    'imageUrl': imageUrl,
    'category': category,
    'author': author,
    'createdAt': createdAt.toIso8601String(),
  };
}

@HiveType(typeId: 5)
class CacheMetadata extends HiveObject {
  @HiveField(0)
  @override
  final String key;

  @HiveField(1)
  final DateTime cachedAt;

  @HiveField(2)
  final DateTime expiresAt;

  @HiveField(3)
  final int version;

  CacheMetadata({
    required this.key,
    required this.cachedAt,
    required this.expiresAt,
    this.version = 1,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}