import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/sync/sync_manager.dart';
import '../../core/utils/time_utils.dart';
import '../../data/models/driver_standing_model.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/standings_provider.dart';
import '../../widgets/banner_ad_widget.dart';
import '../../widgets/common/offline_banner.dart';
import '../../widgets/common/skeleton_loader.dart';
import '../../widgets/common/stitch_primitives.dart';

class StandingsScreen extends ConsumerWidget {
  const StandingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeSubTab = ref.watch(standingsTabProvider);
    final activeYear = getActiveSeasonYear();

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: Column(
          children: [
            // Sticky top bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: const BoxDecoration(
                color: Colors.black,
                border: Border(
                  bottom: BorderSide(color: AppColors.border, width: 2),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$activeYear CHAMPIONSHIP',
                          style: AppTypography.monoSmall.copyWith(
                            color: AppColors.racingGold,
                            fontSize: 10,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'STANDINGS TOWER',
                          style: AppTypography.displayMedium.copyWith(fontSize: 30),
                        ),
                      ],
                    ),
                  ),
                  StitchIconButton(
                    icon: Icons.refresh,
                    tooltip: 'Refresh Standings',
                    onTap: () {
                      SyncManager.instance.syncAll(force: true, reason: 'standings_btn');
                    },
                  ),
                ],
              ),
            ),

            const OfflineBanner(),

            // 0px segmented tab switcher (red active fill!)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: AppColors.backgroundCard,
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Row(
                children: [
                  _buildTabButton(ref, 0, 'DRIVERS', activeSubTab == 0),
                  _buildTabButton(ref, 1, 'CONSTRUCTORS', activeSubTab == 1),
                ],
              ),
            ),

            // Content
            Expanded(
              child: activeSubTab == 0
                  ? _buildDriversTab(ref, activeYear)
                  : _buildConstructorsTab(ref, activeYear),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(WidgetRef ref, int index, String label, bool active) {
    return Expanded(
      child: GestureDetector(
        onTap: () => ref.read(standingsTabProvider.notifier).setTab(index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          color: active ? AppColors.f1Red : Colors.transparent,
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTypography.monoSmall.copyWith(
              color: active ? Colors.white : AppColors.textSecondary,
              fontSize: 11,
              letterSpacing: 1.0,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDriversTab(WidgetRef ref, int year) {
    final standingsAsync = ref.watch(driverStandingsProvider);

    return RefreshIndicator(
      onRefresh: () async {
        await SyncManager.instance.syncAll(force: true, reason: 'standings_pull_refresh');
      },
      color: AppColors.f1Red,
      backgroundColor: AppColors.backgroundCard,
      child: standingsAsync.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 6,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, __) => const StitchSkeletonCard(height: 76),
        ),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: AppColors.f1Red, size: 38),
                const SizedBox(height: 10),
                Text('FAILED TO LOAD STANDINGS', style: AppTypography.headlineSmall),
                const SizedBox(height: 6),
                Text(e.toString(), textAlign: TextAlign.center, style: AppTypography.bodySmall),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () => ref.invalidate(driverStandingsProvider),
                  child: const Text('RETRY'),
                ),
              ],
            ),
          ),
        ),
        data: (drivers) {
          if (drivers.isEmpty) {
            return Center(
              child: Text('NO STANDINGS DATA AVAILABLE', style: AppTypography.monoSmall),
            );
          }

          final leaderPts = parsePts(drivers.first.points);
          final isPreSeason = leaderPts <= 0;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            children: [
              if (isPreSeason) ...[
                _buildPreSeasonBanner(year),
                const SizedBox(height: 12),
              ] else if (drivers.length >= 3) ...[
                _buildPodiumStrip(drivers.take(3).toList()),
                const SizedBox(height: 16),
              ],

              const Center(child: BannerAdWidget()),
              const SizedBox(height: 16),

              // Full driver standings tower
              Container(
                decoration: BoxDecoration(
                  color: AppColors.backgroundCard,
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: const BoxDecoration(
                        color: AppColors.backgroundElevated,
                        border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
                      ),
                      child: Row(
                        children: [
                          SizedBox(width: 34, child: Text('POS', style: _hdrStyle())),
                          Expanded(child: Text('DRIVER', style: _hdrStyle())),
                          SizedBox(
                            width: 52,
                            child: Text(
                              isPreSeason ? 'NO.' : 'GAP',
                              textAlign: TextAlign.right,
                              style: _hdrStyle(),
                            ),
                          ),
                          SizedBox(
                            width: 48,
                            child: Text('PTS', textAlign: TextAlign.right, style: _hdrStyle()),
                          ),
                        ],
                      ),
                    ),
                    ...drivers.asMap().entries.map((entry) {
                      final i = entry.key;
                      final d = entry.value;
                      final pts = parsePts(d.points);
                      final gapStr = isPreSeason
                          ? '#${d.permanentNumber}'
                          : formatPointsGap(leaderPts, pts);
                      final teamColor = getF1TeamColor(
                        d.constructorId.isNotEmpty ? d.constructorId : d.constructorName,
                      );
                      final initial = d.givenName.isNotEmpty ? '${d.givenName[0]}. ' : '';

                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                        decoration: BoxDecoration(
                          color: (!isPreSeason && i == 0)
                              ? AppColors.racingGold.withValues(alpha: 0.05)
                              : Colors.transparent,
                          border: i < drivers.length - 1
                              ? const Border(
                                  bottom: BorderSide(color: AppColors.divider, width: 1),
                                )
                              : null,
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 34,
                              child: Text(
                                isPreSeason
                                    ? '—'
                                    : pad2(int.tryParse(d.position) ?? (i + 1)),
                                style: AppTypography.monoMedium.copyWith(
                                  fontSize: 13,
                                  color: (!isPreSeason && i == 0)
                                      ? AppColors.racingGold
                                      : (!isPreSeason && i < 3)
                                          ? AppColors.textPrimary
                                          : AppColors.textSecondary,
                                ),
                              ),
                            ),
                            Container(width: 3, height: 30, color: teamColor),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$initial${d.familyName}'.toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.titleMedium.copyWith(fontSize: 13.5),
                                  ),
                                  Text(
                                    '${d.constructorName} • #${d.permanentNumber}${(int.tryParse(d.wins) ?? 0) > 0 ? ' • ${d.wins}W' : ''}'
                                        .toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.monoSmall.copyWith(
                                      color: AppColors.textTertiary,
                                      fontSize: 9.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 52,
                              child: Text(
                                gapStr,
                                textAlign: TextAlign.right,
                                style: AppTypography.monoSmall.copyWith(
                                  color: isPreSeason
                                      ? AppColors.textSecondary
                                      : i == 0
                                          ? AppColors.racingGold
                                          : AppColors.redFlag,
                                  fontSize: 10.5,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 48,
                              child: Text(
                                d.points,
                                textAlign: TextAlign.right,
                                style: AppTypography.monoMedium.copyWith(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPreSeasonBanner(int year) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        border: Border.all(color: AppColors.racingGold, width: 1.5),
      ),
      child: Row(
        children: [
          const Icon(Icons.flag_outlined, color: AppColors.racingGold, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$year PRE-SEASON • 0 PTS ON BOARD',
                  style: AppTypography.monoSmall.copyWith(
                    color: AppColors.racingGold,
                    fontSize: 10.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Live points start after Round 1 (Bahrain GP).',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodiumStrip(List<DriverStandingModel> top3) {
    final ordered = [top3[1], top3[0], top3[2]]; // P2, P1, P3
    final labels = ['P2', 'P1 LEADER', 'P3'];
    final accents = [AppColors.racingSilver, AppColors.racingGold, AppColors.racingBronze];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(3, (i) {
        final d = ordered[i];
        final isLeader = i == 1;
        final teamColor = getF1TeamColor(
          d.constructorId.isNotEmpty ? d.constructorId : d.constructorName,
        );

        return Expanded(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: i == 1 ? 6 : 0),
            padding: EdgeInsets.fromLTRB(10, isLeader ? 14 : 10, 10, 10),
            decoration: BoxDecoration(
              color: AppColors.backgroundCard,
              border: Border.all(
                color: isLeader ? AppColors.racingGold : AppColors.border,
                width: isLeader ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      labels[i],
                      style: AppTypography.monoSmall.copyWith(
                        color: accents[i],
                        fontSize: 9,
                      ),
                    ),
                    Container(width: 8, height: 8, color: teamColor),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  d.familyName.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headlineSmall.copyWith(
                    fontSize: isLeader ? 20 : 17,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${d.points} PTS',
                  style: AppTypography.monoMedium.copyWith(
                    fontSize: isLeader ? 15 : 13,
                    color: isLeader ? AppColors.racingGold : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildConstructorsTab(WidgetRef ref, int year) {
    final standingsAsync = ref.watch(constructorStandingsProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(constructorStandingsProvider);
        ref.invalidate(driverStandingsProvider);
      },
      color: AppColors.f1Red,
      backgroundColor: AppColors.backgroundCard,
      child: standingsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.f1Red),
        ),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: AppColors.f1Red, size: 38),
                const SizedBox(height: 10),
                Text('FAILED TO LOAD CONSTRUCTORS', style: AppTypography.headlineSmall),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () => ref.invalidate(constructorStandingsProvider),
                  child: const Text('RETRY'),
                ),
              ],
            ),
          ),
        ),
        data: (teams) {
          if (teams.isEmpty) {
            return Center(
              child: Text('NO CONSTRUCTOR STANDINGS DATA', style: AppTypography.monoSmall),
            );
          }

          final rawMax = parsePts(teams.first.points);
          final isPreSeason = rawMax <= 0;
          final maxPts = rawMax.clamp(1.0, double.infinity);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            children: [
              if (isPreSeason) ...[
                _buildPreSeasonBanner(year),
                const SizedBox(height: 12),
              ],
              Container(
                decoration: BoxDecoration(
                  color: AppColors.backgroundCard,
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Column(
                  children: teams.asMap().entries.map((entry) {
                    final i = entry.key;
                    final t = entry.value;
                    final pts = parsePts(t.points);
                    final ratio = isPreSeason ? 0.0 : (pts / maxPts).clamp(0.04, 1.0);
                    final gapStr = isPreSeason ? 'READY' : formatPointsGap(maxPts, pts);
                    final teamColor = getF1TeamColor(
                      t.constructorId.isNotEmpty ? t.constructorId : t.name,
                    );

                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: (!isPreSeason && i == 0)
                            ? AppColors.racingGold.withValues(alpha: 0.05)
                            : Colors.transparent,
                        border: i < teams.length - 1
                            ? const Border(
                                bottom: BorderSide(color: AppColors.divider, width: 1),
                              )
                            : null,
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              SizedBox(
                                width: 32,
                                child: Text(
                                  isPreSeason
                                      ? '—'
                                      : pad2(int.tryParse(t.position) ?? (i + 1)),
                                  style: AppTypography.monoMedium.copyWith(
                                    color: (!isPreSeason && i == 0)
                                        ? AppColors.racingGold
                                        : AppColors.textSecondary,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t.name.toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.titleMedium.copyWith(fontSize: 14),
                                    ),
                                    Text(
                                      [
                                        if (t.nationality.isNotEmpty) t.nationality,
                                        if ((int.tryParse(t.wins) ?? 0) > 0) '${t.wins} WINS',
                                        gapStr,
                                      ].join(' • ').toUpperCase(),
                                      style: AppTypography.monoSmall.copyWith(
                                        color: AppColors.textTertiary,
                                        fontSize: 9.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${t.points} PTS',
                                style: AppTypography.monoMedium.copyWith(
                                  fontSize: 14,
                                  color: (!isPreSeason && i == 0)
                                      ? AppColors.racingGold
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          LayoutBuilder(
                            builder: (_, constraints) => Container(
                              height: 6,
                              width: constraints.maxWidth,
                              color: AppColors.backgroundElevated,
                              alignment: Alignment.centerLeft,
                              child: Container(
                                height: 6,
                                width: isPreSeason
                                    ? constraints.maxWidth * 0.08
                                    : constraints.maxWidth * ratio,
                                color: isPreSeason
                                    ? teamColor
                                    : i == 0
                                        ? AppColors.racingGold
                                        : i == 1
                                            ? AppColors.f1Red
                                            : teamColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              const Center(child: BannerAdWidget()),
            ],
          );
        },
      ),
    );
  }

  TextStyle _hdrStyle() => AppTypography.monoSmall.copyWith(
        fontSize: 9.5,
        color: AppColors.textTertiary,
        letterSpacing: 0.8,
      );
}
