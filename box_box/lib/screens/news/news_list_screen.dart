import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../core/theme/app_theme.dart';
import '../../core/caching/image_cache_manager.dart';
import '../../core/sync/sync_manager.dart';
import '../../models/news_model.dart';
import '../../providers/news_provider.dart';
import '../../widgets/banner_ad_widget.dart';
import '../../widgets/common/offline_banner.dart';
import '../../widgets/common/skeleton_loader.dart';
import '../../widgets/common/stitch_primitives.dart';
import 'news_detail_screen.dart';

class NewsListScreen extends ConsumerStatefulWidget {
  const NewsListScreen({super.key});

  @override
  ConsumerState<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends ConsumerState<NewsListScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';
  final List<String> _categories = ['All', 'Race', 'Driver', 'Team', 'General'];
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final newsAsync = ref.watch(newsProvider(_selectedCategory));

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: Column(
          children: [
            // Sharp Stitch header bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: const BoxDecoration(
                color: Colors.black,
                border: Border(
                  bottom: BorderSide(color: AppColors.border, width: 2),
                ),
              ),
              child: Row(
                children: [
                  StitchIconButton(
                    icon: Icons.arrow_back,
                    tooltip: 'Back',
                    onTap: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _isSearching
                        ? TextField(
                            controller: _searchController,
                            autofocus: true,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'SEARCH F1 NEWS...',
                              hintStyle: AppTypography.monoSmall.copyWith(
                                color: AppColors.textTertiary,
                              ),
                              border: InputBorder.none,
                            ),
                            onChanged: (val) {
                              setState(() {
                                _searchQuery = val.toLowerCase();
                              });
                            },
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'PADDOCK WIRE',
                                style: AppTypography.monoSmall.copyWith(
                                  color: AppColors.racingGold,
                                  fontSize: 9.5,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              Text(
                                'F1 NEWS',
                                style: AppTypography.displayMedium.copyWith(fontSize: 28),
                              ),
                            ],
                          ),
                  ),
                  StitchIconButton(
                    icon: _isSearching ? Icons.close : Icons.search,
                    tooltip: _isSearching ? 'Close Search' : 'Search News',
                    onTap: () {
                      setState(() {
                        if (_isSearching) {
                          _isSearching = false;
                          _searchQuery = '';
                          _searchController.clear();
                        } else {
                          _isSearching = true;
                        }
                      });
                    },
                  ),
                ],
              ),
            ),
            const OfflineBanner(),
            _buildCategoryChips(),
            Expanded(
              child: newsAsync.when(
                data: (articles) {
                  var filtered = articles;
                  if (_searchQuery.isNotEmpty) {
                    filtered = articles.where((a) {
                      return a.title.toLowerCase().contains(_searchQuery) ||
                          a.summary.toLowerCase().contains(_searchQuery) ||
                          a.body.toLowerCase().contains(_searchQuery);
                    }).toList();
                  }

                  if (filtered.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: () =>
                          SyncManager.instance.syncAll(force: true, reason: 'news_refresh'),
                      color: AppColors.f1Red,
                      backgroundColor: AppColors.backgroundCard,
                      child: ListView(
                        children: [
                          const SizedBox(height: 100),
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.newspaper_outlined, size: 54, color: AppColors.textTertiary),
                                const SizedBox(height: 14),
                                Text(
                                  'NO NEWS ARTICLES FOUND',
                                  style: AppTypography.monoSmall.copyWith(color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () =>
                        SyncManager.instance.syncAll(force: true, reason: 'news_refresh'),
                    color: AppColors.f1Red,
                    backgroundColor: AppColors.backgroundCard,
                    child: _buildNewsList(filtered),
                  );
                },
                loading: () => ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: 5,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, __) => const StitchSkeletonCard(height: 110),
                ),
                error: (_, __) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('UNABLE TO LOAD NEWS', style: AppTypography.headlineSmall),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () =>
                            SyncManager.instance.syncAll(force: true, reason: 'news_retry'),
                        child: const Text('RETRY'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the news list with a banner ad injected after every 2 articles.
  /// Pattern: article, article, AD, article, article, AD, ...
  Widget _buildNewsList(List<NewsModel> articles) {
    // Total items = articles + one ad slot for every 2 articles
    final adSlotCount = articles.length ~/ 2;
    final totalItems = articles.length + adSlotCount;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: totalItems,
      itemBuilder: (context, index) {
        // Every 3rd item (0-indexed positions 2, 5, 8...) is an ad
        final isAdSlot = (index + 1) % 3 == 0;
        if (isAdSlot) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(child: const BannerAdWidget()),
          );
        }
        // Map virtual index to article index
        final adsBefore = index ~/ 3;
        final articleIndex = index - adsBefore;
        if (articleIndex >= articles.length) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _buildListTile(articles[articleIndex]),
        );
      },
    );
  }

  Widget _buildCategoryChips() {

    return SizedBox(
      height: 56,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = _selectedCategory == cat;
          return ChoiceChip(
            label: Text(cat),
            selected: isSelected,
            onSelected: (val) {
              if (val) setState(() => _selectedCategory = cat);
            },
            selectedColor: AppColors.f1Red,
            backgroundColor: AppColors.backgroundCard,
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            side: BorderSide(
              color: isSelected ? AppColors.f1Red : AppColors.divider,
            ),
          );
        },
      ),
    );
  }

  Widget _buildListTile(NewsModel news) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => NewsDetailScreen(news: news)));
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.backgroundCard,
          borderRadius: BorderRadius.zero,
          border: Border.all(color: AppColors.divider),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 3),
            )
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (news.imageUrl != null && news.imageUrl!.isNotEmpty)
              CachedNetworkImage(
                imageUrl: news.imageUrl!,
                cacheManager: BoxBoxImageCache.mediaCache,
                width: 110,
                height: 110,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(color: AppColors.backgroundElevated, width: 110, height: 110),
                errorWidget: (context, url, error) => Image.asset('assets/images/hero_f1.png', width: 110, height: 110, fit: BoxFit.cover),
              )
            else
              Image.asset('assets/images/hero_f1.png', width: 110, height: 110, fit: BoxFit.cover),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.f1Red.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.zero,
                          ),
                          child: Text(
                            news.category.toUpperCase(),
                            style: AppTypography.labelSmall.copyWith(color: AppColors.f1Red, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          timeago.format(news.createdAt),
                          style: const TextStyle(color: AppColors.textTertiary, fontSize: 10),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      news.title,
                      style: AppTypography.titleMedium.copyWith(fontSize: 14, height: 1.3),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    if (news.summary.isNotEmpty)
                      Text(
                        news.summary,
                        style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary, fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
