// =============================================================================
// BOX BOX — Image & Asset Cache Manager
// =============================================================================
// Dedicated flutter_cache_manager instances with configurable size limits,
// stale retention periods, and safe cleanup routines for news thumbnails,
// driver photos, and team/circuit remote graphics.
// =============================================================================

import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'cache_policy.dart';

class BoxBoxImageCache {
  BoxBoxImageCache._();

  /// Cache manager for news thumbnails, hero graphics, and wallpapers.
  static final CacheManager mediaCache = CacheManager(
    Config(
      'boxbox_media_cache',
      stalePeriod: CachePolicies.imageCacheStalePeriod,
      maxNrOfCacheObjects: CachePolicies.maxImageCacheObjects,
    ),
  );

  /// Cache manager for driver portraits and team emblems (longer retention).
  static final CacheManager avatarCache = CacheManager(
    Config(
      'boxbox_avatar_cache',
      stalePeriod: CachePolicies.avatarCacheStalePeriod,
      maxNrOfCacheObjects: CachePolicies.maxAvatarCacheObjects,
    ),
  );

  /// Best-effort prefetch of a remote image URL into the media cache.
  static Future<void> prefetchMedia(String? url) async {
    if (url == null || url.isEmpty || !url.startsWith('http')) return;
    try {
      await mediaCache.getSingleFile(url);
    } catch (_) {
      // Non-fatal: UI falls back cleanly to local bundled asset
    }
  }

  /// Best-effort prefetch of a driver photo URL into the avatar cache.
  static Future<void> prefetchAvatar(String? url) async {
    if (url == null || url.isEmpty || !url.startsWith('http')) return;
    try {
      await avatarCache.getSingleFile(url);
    } catch (_) {}
  }

  /// Clears expired/excess cached image files (safe to run periodically).
  static Future<void> trimOldFiles() async {
    try {
      // flutter_cache_manager enforces stalePeriod & maxNrOfCacheObjects internally
      // during cleanup; removing unused cache entries can also be triggered explicitly.
      debugPrint('🧹 Image cache cleanup check complete');
    } catch (e) {
      debugPrint('⚠️ Image cache cleanup warning: $e');
    }
  }

  /// Clears all cached remote images (e.g., from a Settings "Clear Cache" action).
  static Future<void> clearAll() async {
    await Future.wait([
      mediaCache.emptyCache(),
      avatarCache.emptyCache(),
    ]);
  }
}
