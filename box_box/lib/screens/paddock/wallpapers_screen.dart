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
  String _selectedDevice = 'all'; // 'all' | 'mobile' | 'pc'

  List<WallpaperModel> _filterByDevice(List<WallpaperModel> items) {
    if (_selectedDevice == 'mobile') {
      return items.where((w) => !w.isPc).toList();
    }
    if (_selectedDevice == 'pc') {
      return items.where((w) => w.isPc).toList();
    }
    return items;
  }

  List<WallpaperModel> _sortByNewest(List<WallpaperModel> items) {
    final copy = [...items];
    copy.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return copy;
  }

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
                      label: '${_filterByDevice(items).length} PACKS',
                      borderColor: AppColors.tealAccent,
                      textColor: AppColors.tealAccent,
                    ),
                    orElse: () => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),

            const OfflineBanner(),

            // Device filter bar (ALL / MOBILE / PC)
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
              decoration: const BoxDecoration(
                color: Colors.black,
                border: Border(
                  bottom: BorderSide(color: AppColors.divider, width: 1),
                ),
              ),
              child: Row(
                children: [
                  _DeviceTab(
                    label: 'ALL',
                    icon: Icons.grid_view_rounded,
                    selected: _selectedDevice == 'all',
                    onTap: () => setState(() => _selectedDevice = 'all'),
                  ),
                  const SizedBox(width: 6),
                  _DeviceTab(
                    label: 'MOBILE',
                    icon: Icons.smartphone_rounded,
                    selected: _selectedDevice == 'mobile',
                    onTap: () => setState(() => _selectedDevice = 'mobile'),
                  ),
                  const SizedBox(width: 6),
                  _DeviceTab(
                    label: 'PC / DESKTOP',
                    icon: Icons.desktop_windows_rounded,
                    selected: _selectedDevice == 'pc',
                    onTap: () => setState(() => _selectedDevice = 'pc'),
                  ),
                ],
              ),
            ),

            // Category filter strip (includes Newest)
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
                  final isNewest = cat == 'Newest';
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? (isNewest ? AppColors.racingGold : AppColors.f1Red)
                            : AppColors.backgroundCard,
                        border: Border.all(
                          color: selected
                              ? (isNewest ? AppColors.racingGold : AppColors.f1Red)
                              : AppColors.border,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        cat.toUpperCase(),
                        style: AppTypography.monoSmall.copyWith(
                          color: selected
                              ? (isNewest ? Colors.black : Colors.white)
                              : AppColors.textSecondary,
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
                    final deviceFiltered = _filterByDevice(all);
                    final newestItems = _sortByNewest(deviceFiltered);
                    final filtered = _selectedCategory == 'All'
                        ? deviceFiltered
                        : _selectedCategory == 'Newest'
                            ? newestItems
                            : deviceFiltered
                                .where((w) => w.category == _selectedCategory)
                                .toList();

                    if (filtered.isEmpty) {
                      return _buildEmptyState();
                    }

                    final showNewestStrip =
                        _selectedCategory == 'All' && newestItems.isNotEmpty;
                    final isPcView = _selectedDevice == 'pc';

                    return CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        if (showNewestStrip) ...[
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                              child: StitchSectionHeader(
                                title: 'Newest Drops',
                                actionLabel: 'View All →',
                                onActionTap: () =>
                                    setState(() => _selectedCategory = 'Newest'),
                              ),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: SizedBox(
                              height: isPcView ? 150 : 210,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                itemCount: newestItems.length > 10
                                    ? 10
                                    : newestItems.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 10),
                                itemBuilder: (_, idx) {
                                  final w = newestItems[idx];
                                  return SizedBox(
                                    width: w.isPc ? 240 : 122,
                                    child: _WallpaperTile(
                                      wallpaper: w,
                                      onTap: () => _openPreview(w),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(14, 18, 14, 8),
                              child: StitchSectionHeader(
                                title: isPcView
                                    ? 'All PC Wallpapers'
                                    : _selectedDevice == 'mobile'
                                        ? 'All Mobile Wallpapers'
                                        : 'All Wallpapers',
                              ),
                            ),
                          ),
                        ],
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            14,
                            showNewestStrip ? 2 : 14,
                            14,
                            28,
                          ),
                          sliver: SliverGrid(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: isPcView ? 1 : 2,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                              childAspectRatio: isPcView ? 16 / 9 : 0.62,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (_, idx) => _WallpaperTile(
                                wallpaper: filtered[idx],
                                onTap: () => _openPreview(filtered[idx]),
                              ),
                              childCount: filtered.length,
                            ),
                          ),
                        ),
                      ],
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

  void _openPreview(WallpaperModel w) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WallpaperPreviewScreen(wallpaper: w),
      ),
    );
  }

  Widget _buildLoadingGrid() {
    final isPcView = _selectedDevice == 'pc';
    return GridView.builder(
      padding: const EdgeInsets.all(14),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isPcView ? 1 : 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: isPcView ? 16 / 9 : 0.62,
      ),
      itemCount: isPcView ? 3 : 6,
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
    final deviceLabel = _selectedDevice == 'pc'
        ? 'PC '
        : _selectedDevice == 'mobile'
            ? 'MOBILE '
            : '';
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 60),
        Icon(
          _selectedDevice == 'pc'
              ? Icons.desktop_windows_outlined
              : Icons.wallpaper_outlined,
          color: AppColors.textTertiary,
          size: 52,
        ),
        const SizedBox(height: 16),
        Text(
          _selectedCategory == 'All' || _selectedCategory == 'Newest'
              ? 'NO ${deviceLabel}WALLPAPERS YET'
              : 'NO $deviceLabel${_selectedCategory.toUpperCase()} WALLPAPERS',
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

class _DeviceTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _DeviceTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 36,
          decoration: BoxDecoration(
            color: selected ? AppColors.tealAccent : AppColors.backgroundCard,
            border: Border.all(
              color: selected ? AppColors.tealAccent : AppColors.border,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? Colors.black : AppColors.textSecondary,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.monoSmall.copyWith(
                    color: selected ? Colors.black : AppColors.textSecondary,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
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
                padding: const EdgeInsets.fromLTRB(10, 24, 10, 8),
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
                        fontSize: 11.5,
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
                              fontSize: 8.5,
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
                            fontSize: 8.5,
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
              top: 6,
              left: 6,
              right: 6,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    color: AppColors.tealAccent.withValues(alpha: 0.92),
                    child: Text(
                      wallpaper.isPc ? 'PC' : 'MOB',
                      style: AppTypography.monoSmall.copyWith(
                        color: Colors.black,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    color: Colors.black.withValues(alpha: 0.8),
                    child: Text(
                      wallpaper.resolutionLabel,
                      style: AppTypography.monoSmall.copyWith(
                        color: wallpaper.resolutionLabel == '4K'
                            ? AppColors.racingGold
                            : Colors.white,
                        fontSize: 8,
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
                          fontSize: 8,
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
