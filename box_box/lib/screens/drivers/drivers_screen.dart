import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/caching/image_cache_manager.dart';
import '../../core/sync/sync_manager.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_utils.dart';
import '../../providers/driver_provider.dart';
import '../../widgets/common/offline_banner.dart';
import '../../widgets/common/skeleton_loader.dart';
import '../../widgets/common/stitch_primitives.dart';

class DriversScreen extends ConsumerStatefulWidget {
  const DriversScreen({super.key});

  @override
  ConsumerState<DriversScreen> createState() => _DriversScreenState();
}

class _DriversScreenState extends ConsumerState<DriversScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final driversAsyncValue = ref.watch(latestDriversProvider);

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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${getActiveSeasonYear()} GRID',
                          style: AppTypography.monoSmall.copyWith(
                            color: AppColors.racingGold,
                            fontSize: 9.5,
                            letterSpacing: 1.0,
                          ),
                        ),
                        Text(
                          'DRIVERS',
                          style: AppTypography.displayMedium.copyWith(fontSize: 28),
                        ),
                      ],
                    ),
                  ),
                  StitchIconButton(
                    icon: Icons.refresh,
                    tooltip: 'Refresh Drivers',
                    onTap: () => SyncManager.instance.syncAll(force: true, reason: 'drivers_btn'),
                  ),
                ],
              ),
            ),

            const OfflineBanner(),

            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: TextField(
                controller: _searchController,
                style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'SEARCH DRIVER, TEAM, #NO...',
                  hintStyle: AppTypography.monoSmall.copyWith(
                    color: AppColors.textTertiary,
                    fontSize: 10.5,
                  ),
                  prefixIcon: const Icon(Icons.search, color: AppColors.racingGold, size: 18),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: AppColors.textSecondary, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.backgroundCard,
                  enabledBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: BorderSide(color: AppColors.f1Red, width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
                onChanged: (value) {
                  setState(() => _searchQuery = value.toLowerCase());
                },
              ),
            ),

            // Drivers list
            Expanded(
              child: driversAsyncValue.when(
                data: (drivers) {
                  final filteredDrivers = _searchQuery.isEmpty
                      ? drivers
                      : drivers.where((d) {
                          final name = (d.fullName ?? d.broadcastName ?? '').toLowerCase();
                          final team = (d.teamName ?? '').toLowerCase();
                          final acronym = (d.nameAcronym ?? '').toLowerCase();
                          final number = d.driverNumber?.toString() ?? '';
                          return name.contains(_searchQuery) ||
                              team.contains(_searchQuery) ||
                              acronym.contains(_searchQuery) ||
                              number.contains(_searchQuery);
                        }).toList();

                  if (filteredDrivers.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.search_off, color: AppColors.textTertiary, size: 44),
                          const SizedBox(height: 12),
                          Text(
                            _searchQuery.isEmpty
                                ? 'NO DRIVERS SYNCED YET'
                                : 'NO DRIVERS MATCH "$_searchQuery"'.toUpperCase(),
                            style: AppTypography.monoSmall.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () =>
                        SyncManager.instance.syncAll(force: true, reason: 'drivers_pull'),
                    color: AppColors.f1Red,
                    backgroundColor: AppColors.backgroundCard,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                      itemCount: filteredDrivers.length,
                      itemBuilder: (context, index) {
                        final driver = filteredDrivers[index];
                        final teamColor = _parseColor(driver.teamColour) ??
                            getF1TeamColor(driver.teamName ?? '');
                        final hasHeadshot =
                            driver.headshotUrl != null && driver.headshotUrl!.isNotEmpty;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundCard,
                            border: Border.all(color: AppColors.border, width: 1),
                          ),
                          child: IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(width: 4, color: teamColor),
                                Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: AppColors.backgroundElevated,
                                      border: Border.all(color: AppColors.border, width: 1),
                                    ),
                                    child: hasHeadshot
                                        ? CachedNetworkImage(
                                            imageUrl: driver.headshotUrl!,
                                            cacheManager: BoxBoxImageCache.avatarCache,
                                            fit: BoxFit.cover,
                                            alignment: Alignment.topCenter,
                                            errorWidget: (_, __, ___) =>
                                                _numberBadge(driver.driverNumber, teamColor),
                                          )
                                        : _numberBadge(driver.driverNumber, teamColor),
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          (driver.fullName ?? driver.broadcastName ?? 'UNKNOWN')
                                              .toUpperCase(),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.titleMedium.copyWith(
                                            color: Colors.white,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          [
                                            if ((driver.teamName ?? '').isNotEmpty)
                                              driver.teamName!.toUpperCase(),
                                            if (driver.driverNumber != null)
                                              '#${driver.driverNumber}',
                                          ].join(' • '),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.monoSmall.copyWith(
                                            color: AppColors.textSecondary,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(right: 14),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      if (driver.nameAcronym != null)
                                        Text(
                                          driver.nameAcronym!,
                                          style: AppTypography.headlineSmall.copyWith(
                                            color: AppColors.racingGold,
                                            fontSize: 20,
                                          ),
                                        ),
                                      if ((driver.countryCode ?? '').isNotEmpty)
                                        Text(
                                          '${countryFlagEmoji(driver.countryCode!)} ${driver.countryCode}',
                                          style: AppTypography.monoSmall.copyWith(
                                            fontSize: 9.5,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
                loading: () => ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                  itemCount: 8,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, __) => const StitchSkeletonCard(height: 70),
                ),
                error: (_, __) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, color: AppColors.f1Red, size: 42),
                        const SizedBox(height: 14),
                        Text('UNABLE TO LOAD DRIVERS', style: AppTypography.headlineSmall),
                        const SizedBox(height: 6),
                        Text(
                          'Check your connection and try again.',
                          style: AppTypography.bodySmall,
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton(
                          onPressed: () =>
                              SyncManager.instance.syncAll(force: true, reason: 'drivers_retry'),
                          child: const Text('RETRY'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _numberBadge(int? number, Color teamColor) {
    return Container(
      color: teamColor.withValues(alpha: 0.2),
      alignment: Alignment.center,
      child: Text(
        number?.toString() ?? '--',
        style: AppTypography.monoMedium.copyWith(color: Colors.white, fontSize: 16),
      ),
    );
  }

  Color? _parseColor(String? hexColor) {
    if (hexColor == null || hexColor.isEmpty) return null;
    try {
      final hex = hexColor.replaceAll('#', '');
      if (hex.length == 6) {
        return Color(int.parse('FF$hex', radix: 16));
      }
    } catch (_) {}
    return null;
  }
}
