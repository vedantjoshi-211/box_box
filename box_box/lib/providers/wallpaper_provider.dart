import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../core/database/app_database.dart';
import '../core/network/api_config.dart';
import '../data/models/wallpaper_model.dart';

const List<String> kWallpaperCategories = [
  'All',
  'Newest',
  'Cars',
  'Drivers',
  'Teams',
  'Circuits',
  'Minimal',
  'Race Moments',
];

class WallpapersNotifier extends AsyncNotifier<List<WallpaperModel>> {
  static const _cacheKey = 'cached_wallpapers_json';

  @override
  Future<List<WallpaperModel>> build() async {
    return _load();
  }

  Future<List<WallpaperModel>> _load() async {
    try {
      final url = '${ApiConfig.backendUrl}/api/wallpapers/public?limit=100';
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final List raw = data['wallpapers'] as List? ?? [];
        final parsed = raw
            .whereType<Map<String, dynamic>>()
            .map(WallpaperModel.fromJson)
            .where((w) => w.imageUrl.isNotEmpty)
            .toList();

        // Persist for offline browsing
        await AppDatabase.instance.setAppState(_cacheKey, jsonEncode(raw));
        return parsed;
      }
      throw Exception('Wallpapers HTTP ${response.statusCode}');
    } catch (e) {
      debugPrint('⚠️ Wallpapers fetch failed, falling back to cache: $e');
      try {
        final cached = await AppDatabase.instance.getAppState(_cacheKey);
        if (cached != null && cached.isNotEmpty) {
          final List raw = jsonDecode(cached) as List;
          return raw
              .whereType<Map<String, dynamic>>()
              .map(WallpaperModel.fromJson)
              .where((w) => w.imageUrl.isNotEmpty)
              .toList();
        }
      } catch (_) {}
      rethrow;
    }
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(_load);
  }

  /// Best-effort download counter increment (both optimistic UI and backend).
  Future<void> recordDownload(String id) async {
    final current = state.value;
    if (current != null) {
      state = AsyncValue.data(
        current
            .map((w) => w.id == id ? w.copyWith(downloads: w.downloads + 1) : w)
            .toList(),
      );
    }
    try {
      await http
          .post(Uri.parse('${ApiConfig.backendUrl}/api/wallpapers/$id/download'))
          .timeout(const Duration(seconds: 6));
    } catch (_) {
      // Non-blocking analytics counter
    }
  }
}

final wallpapersProvider =
    AsyncNotifierProvider<WallpapersNotifier, List<WallpaperModel>>(
  WallpapersNotifier.new,
);
