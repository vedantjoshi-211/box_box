// =============================================================================
// BOX BOX — Cache Service
// =============================================================================
// Hive-based offline caching with TTL support
// =============================================================================

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'cache_models.dart';

class CacheService {
  CacheService._();
  static final CacheService instance = CacheService._();

  static const String _boxMeetings = 'meetings';
  static const String _boxSessions = 'sessions';
  static const String _boxDriverStandings = 'driver_standings';
  static const String _boxConstructorStandings = 'constructor_standings';
  static const String _boxNews = 'news';
  static const String _boxMetadata = 'metadata';

  static const String _boxDriverStandingsMeta = 'driver_standings_v3';
  static const String _boxConstructorStandingsMeta = 'constructor_standings_v3';

  // TTL configurations (in hours)
  static const int _ttlMeetingsHours = 24;
  static const int _ttlSessionsHours = 24;
  static const int _ttlStandingsHours = 2;
  static const int _ttlNewsHours = 12;

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(CachedMeetingAdapter());
    Hive.registerAdapter(CachedSessionAdapter());
    Hive.registerAdapter(CachedDriverStandingAdapter());
    Hive.registerAdapter(CachedConstructorStandingAdapter());
    Hive.registerAdapter(CachedNewsArticleAdapter());
    Hive.registerAdapter(CacheMetadataAdapter());

    // Open boxes
    await Future.wait([
      Hive.openBox<CachedMeeting>(_boxMeetings),
      Hive.openBox<CachedSession>(_boxSessions),
      Hive.openBox<CachedDriverStanding>(_boxDriverStandings),
      Hive.openBox<CachedConstructorStanding>(_boxConstructorStandings),
      Hive.openBox<CachedNewsArticle>(_boxNews),
      Hive.openBox<CacheMetadata>(_boxMetadata),
    ]);

    _initialized = true;
    print('✅ CacheService initialized');
  }

  // ─── Metadata Helpers ────────────────────────────────────────────────────

  Future<void> _setMetadata(String key, int ttlHours) async {
    if (!_initialized) return;
    final box = Hive.box<CacheMetadata>(_boxMetadata);
    final now = DateTime.now();
    await box.put(key, CacheMetadata(
      key: key,
      cachedAt: now,
      expiresAt: now.add(Duration(hours: ttlHours)),
    ));
  }

  bool _isValid(String key) {
    if (!_initialized) return false;
    final box = Hive.box<CacheMetadata>(_boxMetadata);
    final metadata = box.get(key);
    return metadata != null && !metadata.isExpired;
  }

  // ─── Meetings ────────────────────────────────────────────────────────────

  Future<void> cacheMeetings(List<Map<String, dynamic>> meetings) async {
    if (!_initialized) return;
    final box = Hive.box<CachedMeeting>(_boxMeetings);
    await box.clear();
    for (final m in meetings) {
      await box.put(m['meeting_key'], CachedMeeting.fromJson(m));
    }
    await _setMetadata(_boxMeetings, _ttlMeetingsHours);
  }

  List<CachedMeeting> getCachedMeetings() {
    if (!_isValid(_boxMeetings)) return [];
    final box = Hive.box<CachedMeeting>(_boxMeetings);
    return box.values.toList()
      ..sort((a, b) => (a.dateStart ?? DateTime(0)).compareTo(b.dateStart ?? DateTime(0)));
  }

  // ─── Sessions ────────────────────────────────────────────────────────────

  Future<void> cacheSessions(List<Map<String, dynamic>> sessions) async {
    if (!_initialized) return;
    final box = Hive.box<CachedSession>(_boxSessions);
    await box.clear();
    for (final s in sessions) {
      await box.put(s['session_key'], CachedSession.fromJson(s));
    }
    await _setMetadata(_boxSessions, _ttlSessionsHours);
  }

  List<CachedSession> getCachedSessions() {
    if (!_isValid(_boxSessions)) return [];
    final box = Hive.box<CachedSession>(_boxSessions);
    return box.values.toList();
  }

  List<CachedSession> getCachedSessionsForMeeting(int meetingKey) {
    if (!_isValid(_boxSessions)) return [];
    final box = Hive.box<CachedSession>(_boxSessions);
    return box.values.where((s) => s.meetingKey == meetingKey).toList()
      ..sort((a, b) => (a.dateStart ?? DateTime(0)).compareTo(b.dateStart ?? DateTime(0)));
  }

  // ─── Driver Standings ────────────────────────────────────────────────────

  Future<void> cacheDriverStandings(List<Map<String, dynamic>> standings) async {
    if (!_initialized) return;
    final box = Hive.box<CachedDriverStanding>(_boxDriverStandings);
    await box.clear();
    for (final s in standings) {
      await box.put(s['position'], CachedDriverStanding.fromJson(s));
    }
    await _setMetadata(_boxDriverStandingsMeta, _ttlStandingsHours);
  }

  List<CachedDriverStanding> getCachedDriverStandings() {
    if (!_isValid(_boxDriverStandingsMeta)) return [];
    final box = Hive.box<CachedDriverStanding>(_boxDriverStandings);
    return box.values.toList()
      ..sort((a, b) => (int.tryParse(a.position) ?? 0).compareTo(int.tryParse(b.position) ?? 0));
  }

  // ─── Constructor Standings ───────────────────────────────────────────────

  Future<void> cacheConstructorStandings(List<Map<String, dynamic>> standings) async {
    if (!_initialized) return;
    final box = Hive.box<CachedConstructorStanding>(_boxConstructorStandings);
    await box.clear();
    for (final s in standings) {
      await box.put(s['position'], CachedConstructorStanding.fromJson(s));
    }
    await _setMetadata(_boxConstructorStandingsMeta, _ttlStandingsHours);
  }

  List<CachedConstructorStanding> getCachedConstructorStandings() {
    if (!_isValid(_boxConstructorStandingsMeta)) return [];
    final box = Hive.box<CachedConstructorStanding>(_boxConstructorStandings);
    return box.values.toList()
      ..sort((a, b) => (int.tryParse(a.position) ?? 0).compareTo(int.tryParse(b.position) ?? 0));
  }

  // ─── News ────────────────────────────────────────────────────────────────

  Future<void> cacheNews(List<Map<String, dynamic>> articles, String category) async {
    if (!_initialized) return;
    final box = Hive.box<CachedNewsArticle>(_boxNews);
    final normalized = category.toLowerCase();
    final key = 'news_$normalized';

    if (normalized == 'all') {
      await box.clear();
    } else {
      final keysToDelete = box.keys
          .where((k) => box.get(k)?.category.toLowerCase() == normalized)
          .toList();
      for (final k in keysToDelete) {
        await box.delete(k);
      }
    }

    for (final a in articles) {
      try {
        final cached = CachedNewsArticle.fromJson(a);
        await box.put('${cached.category}_${cached.id}', cached);
      } catch (e) {
        debugPrint('⚠️ Failed to cache news item: $e');
      }
    }
    await _setMetadata(key, _ttlNewsHours);
  }

  List<CachedNewsArticle> getCachedNews(String category) {
    final normalized = category.toLowerCase();
    final key = 'news_$normalized';
    if (!_isValid(key)) return [];
    final box = Hive.box<CachedNewsArticle>(_boxNews);
    final items = normalized == 'all'
        ? box.values.toList()
        : box.values
            .where((a) => a.category.toLowerCase() == normalized)
            .toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  // ─── Clear All ───────────────────────────────────────────────────────────

  Future<void> clearAll() async {
    await Future.wait([
      Hive.box<CachedMeeting>(_boxMeetings).clear(),
      Hive.box<CachedSession>(_boxSessions).clear(),
      Hive.box<CachedDriverStanding>(_boxDriverStandings).clear(),
      Hive.box<CachedConstructorStanding>(_boxConstructorStandings).clear(),
      Hive.box<CachedNewsArticle>(_boxNews).clear(),
      Hive.box<CacheMetadata>(_boxMetadata).clear(),
    ]);
  }

  // ─── Status ──────────────────────────────────────────────────────────────

  Map<String, dynamic> getCacheStatus() {
    return {
      'meetings': {
        'count': Hive.box<CachedMeeting>(_boxMeetings).length,
        'valid': _isValid(_boxMeetings),
      },
      'sessions': {
        'count': Hive.box<CachedSession>(_boxSessions).length,
        'valid': _isValid(_boxSessions),
      },
      'driver_standings': {
        'count': Hive.box<CachedDriverStanding>(_boxDriverStandings).length,
        'valid': _isValid(_boxDriverStandings),
      },
      'constructor_standings': {
        'count': Hive.box<CachedConstructorStanding>(_boxConstructorStandings).length,
        'valid': _isValid(_boxConstructorStandings),
      },
      'news': {
        'count': Hive.box<CachedNewsArticle>(_boxNews).length,
        'valid': _isValid('news_all'),
      },
    };
  }
}