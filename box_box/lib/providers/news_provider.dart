import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/sync/sync_manager.dart';
import '../models/news_model.dart';
import '../services/notification_service.dart';

/// Reactive SWR stream of F1 news articles backed by Drift SQLite.
/// Displays cached articles immediately while refreshing silently in background.
final newsProvider = StreamProvider.family<List<NewsModel>, String?>((ref, category) {
  final manager = SyncManager.instance;
  final cacheCategory = (category ?? 'all').toLowerCase().trim();

  // Trigger background SWR refresh on watch
  unawaited(manager.newsRepo.syncCategory(cacheCategory, phase: manager.currentPhase));

  // Auto-refresh when a push notification announces a new article
  final sub = NotificationService.onNotificationReceived.listen((_) {
    manager.newsRepo.syncCategory(cacheCategory, phase: manager.currentPhase, force: true);
  });
  ref.onDispose(() => sub.cancel());

  return manager.newsRepo.watchNews(category);
});
