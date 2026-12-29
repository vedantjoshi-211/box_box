import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/caching/image_cache_manager.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/wallpaper_model.dart';
import '../../providers/wallpaper_provider.dart';
import '../../widgets/common/offline_banner.dart';
import '../../widgets/common/stitch_primitives.dart';
import 'wallpaper_preview_screen.dart';

class WallpapersScreen extends ConsumerStatefulWidget {
  const WallpapersScreen({super.key});

  @override
  ConsumerState<WallpapersScreen> createState() => _WallpapersScreenState();
}

class _WallpapersScreenState extends ConsumerState<WallpapersScreen> {
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final wallpapersAsync = ref.watch(wallpapersProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: Column(
          children: [
            // Header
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PADDOCK CLUB',
                          style: AppTypography.monoSmall.copyWith(
                            color: AppColors.racingGold,
                            fontSize: 9.5,
                          ),
                        ),
                        Text(
                          'F1 WALLPAPERS',
                          style: AppTypography.displayMedium.copyWith(fontSize: 28),
                        ),
                      ],
                    ),
                  ),
                  wallpapersAsync.maybeWhen(
                    data: (items) => StitchBadge(
                      label: '${items.length} PACKS',
                      borderColor: AppColors.tealAccent,
                      textColor: AppColors.tealAccent,
                    ),
                    orElse: () => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),

            const OfflineBanner(),

            // Category filter strip
            Container(
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.backgroundSecondary,
                border: Border(
                  bottom: BorderSide(color: AppColors.border, width: 1),
                ),
              ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                itemCount: kWallpaperCategories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (_, idx) {
                  final cat = kWallpaperCategories[idx];
                  final selected = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? AppColors.f1Red : AppColors.backgroundCard,
                        border: Border.all(
                          color: selected ? AppColors.f1Red : AppColors.border,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        cat.toUpperCase(),
                        style: AppTypography.monoSmall.copyWith(
                          color: selected ? Colors.white : AppColors.textSecondary,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Body
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.read(wallpapersProvider.notifier).refresh(),
                color: AppColors.f1Red,
                backgroundColor: AppColors.backgroundCard,
                child: wallpapersAsync.when(
                  loading: () => _buildLoadingGrid(),
                  error: (_, __) => _buildErrorState(),
                  data: (all) {
                    final filtered = _selectedCategory == 'All'
                        ? all
                        : all.where((w) => w.category == _selectedCategory).toList();
                    if (filtered.isEmpty) {
                      return _buildEmptyState();
                    }
                    return GridView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.56,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (_, idx) => _WallpaperTile(
                        wallpaper: filtered[idx],
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                WallpaperPreviewScreen(wallpaper: filtered[idx]),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(14),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.56,
      ),
      itemCount: 6,
      itemBuilder: (_, __) => Container(
        decoration: BoxDecoration(
          color: AppColors.backgroundCard,
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: const Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              color: AppColors.f1Red,
              strokeWidth: 2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 60),
        const Icon(Icons.wallpaper_outlined, color: AppColors.textTertiary, size: 52),
        const SizedBox(height: 16),
        Text(
          _selectedCategory == 'All'
              ? 'NO WALLPAPERS YET'
              : 'NO ${_selectedCategory.toUpperCase()} WALLPAPERS',
          textAlign: TextAlign.center,
          style: AppTypography.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Pull down to refresh once new wallpapers are uploaded.',
          textAlign: TextAlign.center,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 60),
        const Icon(Icons.wifi_off_outlined, color: AppColors.f1Red, size: 48),
        const SizedBox(height: 16),
        Text(
          'UNABLE TO LOAD WALLPAPERS',
          textAlign: TextAlign.center,
          style: AppTypography.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Check your internet connection and tap retry.',
          textAlign: TextAlign.center,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 20),
        Center(
          child: ElevatedButton.icon(
            onPressed: () => ref.read(wallpapersProvider.notifier).refresh(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.f1Red,
              foregroundColor: Colors.white,
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            ),
            icon: const Icon(Icons.refresh, size: 18),
            label: Text(
              'RETRY',
              style: AppTypography.labelLarge.copyWith(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

class _WallpaperTile extends StatelessWidget {
  final WallpaperModel wallpaper;
  final VoidCallback onTap;

  const _WallpaperTile({required this.wallpaper, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.backgroundCard,
          border: Border.all(
            color: wallpaper.isFeatured ? AppColors.racingGold : AppColors.border,
            width: wallpaper.isFeatured ? 1.5 : 1,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: wallpaper.thumbnailUrl,
              cacheManager: BoxBoxImageCache.mediaCache,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                color: AppColors.backgroundElevated,
              ),
              errorWidget: (_, __, ___) => const Center(
                child: Icon(
                  Icons.broken_image_outlined,
                  color: AppColors.textTertiary,
                  size: 32,
                ),
              ),
            ),
            // Bottom gradient + title
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 26, 10, 9),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.92),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      wallpaper.title.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleMedium.copyWith(
                        fontSize: 12,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            wallpaper.team.isNotEmpty
                                ? wallpaper.team.toUpperCase()
                                : wallpaper.category.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.monoSmall.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 9,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.download_rounded,
                          color: AppColors.tealAccent,
                          size: 11,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${wallpaper.downloads}',
                          style: AppTypography.monoSmall.copyWith(
                            color: AppColors.tealAccent,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Top badges
            Positioned(
              top: 7,
              left: 7,
              right: 7,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    color: Colors.black.withValues(alpha: 0.8),
                    child: Text(
                      wallpaper.resolutionLabel,
                      style: AppTypography.monoSmall.copyWith(
                        color: wallpaper.resolutionLabel == '4K'
                            ? AppColors.racingGold
                            : Colors.white,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (wallpaper.isFeatured)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      color: AppColors.racingGold,
                      child: Text(
                        'TOP',
                        style: AppTypography.monoSmall.copyWith(
                          color: Colors.black,
                          fontSize: 8.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
