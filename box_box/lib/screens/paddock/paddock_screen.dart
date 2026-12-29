import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/banner_ad_widget.dart';
import '../../widgets/common/offline_banner.dart';
import '../../widgets/common/stitch_primitives.dart';
import '../drivers/drivers_screen.dart';
import '../news/news_list_screen.dart';
import '../profile/contact_us_screen.dart';
import '../profile/privacy_policy_screen.dart';
import '../profile/profile_screen.dart';
import '../profile/terms_conditions_screen.dart';
import 'reaction_test_screen.dart';
import 'team_radio_screen.dart';
import 'wallpapers_screen.dart';

/// PADDOCK CLUB Hub — connects every secondary screen in the app
/// using the sharp 0px Stitch motorsport telemetry aesthetic.
class PaddockScreen extends StatelessWidget {
  const PaddockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: Column(
          children: [
            // Header bar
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
                  ClipRRect(
                    child: Image.asset(
                      'assets/images/icon.png',
                      width: 38,
                      height: 38,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'EXCLUSIVE FAN HUB',
                          style: AppTypography.monoSmall.copyWith(
                            color: AppColors.racingGold,
                            fontSize: 10,
                            letterSpacing: 1.0,
                          ),
                        ),
                        Text(
                          'PADDOCK CLUB',
                          style: AppTypography.displayMedium.copyWith(fontSize: 30),
                        ),
                      ],
                    ),
                  ),
                  StitchIconButton(
                    icon: Icons.person_outline,
                    tooltip: 'Profile',
                    onTap: () => _open(context, const ProfileScreen()),
                  ),
                ],
              ),
            ),

            const OfflineBanner(),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                children: [
                  // Featured hero banner with Stitch wet F1 car
                  GestureDetector(
                    onTap: () => _open(context, const NewsListScreen()),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.backgroundCard,
                        border: Border.all(color: AppColors.f1Red, width: 1.5),
                      ),
                      child: Stack(
                        children: [
                          Image.asset(
                            'assets/images/hero_f1.png',
                            height: 132,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    AppColors.backgroundPrimary.withValues(alpha: 0.92),
                                    AppColors.backgroundPrimary.withValues(alpha: 0.35),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const StitchBadge(
                                    label: 'PADDOCK WIRE',
                                    borderColor: AppColors.racingGold,
                                    textColor: AppColors.racingGold,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'LATEST F1 NEWS & STORIES',
                                    style: AppTypography.headlineMedium.copyWith(fontSize: 24),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'TECHNICAL • RACE • DRIVER UPDATES →',
                                    style: AppTypography.monoSmall.copyWith(
                                      color: AppColors.racingGold,
                                      fontSize: 9.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const StitchSectionHeader(title: 'Explore'),
                  const SizedBox(height: 10),

                  _buildGridTile(
                    context,
                    index: '01',
                    title: 'DRIVERS GRID',
                    subtitle: 'Search all active F1 drivers, numbers & teams',
                    icon: Icons.sports_motorsports_outlined,
                    accent: AppColors.f1Red,
                    onTap: () => _open(context, const DriversScreen()),
                  ),
                  const SizedBox(height: 8),
                  _buildGridTile(
                    context,
                    index: '02',
                    title: 'TEAM RADIO STUDIO',
                    subtitle: 'Create custom official-style F1 radio cards',
                    icon: Icons.podcasts_outlined,
                    accent: AppColors.racingGold,
                    onTap: () => _open(context, const TeamRadioScreen()),
                  ),
                  const SizedBox(height: 16),
                  const Center(child: BannerAdWidget()),
                  const SizedBox(height: 16),
                  _buildGridTile(
                    context,
                    index: '03',
                    title: 'START REACTION TEST',
                    subtitle: 'Test your reflexes against the 5 red lights',
                    icon: Icons.timer_outlined,
                    accent: AppColors.f1Red,
                    onTap: () => _open(context, const ReactionTestScreen()),
                  ),
                  const SizedBox(height: 8),
                  _buildGridTile(
                    context,
                    index: '04',
                    title: 'F1 WALLPAPERS',
                    subtitle: 'Curated high-res team wallpaper packs',
                    icon: Icons.wallpaper_outlined,
                    accent: AppColors.tealAccent,
                    badgeLabel: 'SOON',
                    onTap: () => _open(context, const WallpapersScreen()),
                  ),
                  const SizedBox(height: 8),
                  _buildGridTile(
                    context,
                    index: '05',
                    title: 'FAN COMMUNITY',
                    subtitle: 'Join the official WhatsApp paddock chat',
                    icon: Icons.forum_outlined,
                    accent: const Color(0xFF25D366),
                    onTap: () => _launchExternal('https://chat.whatsapp.com/KcUlGGAfQZy2DpBUVVOAEh'),
                  ),

                  const SizedBox(height: 20),

                  const StitchSectionHeader(title: 'Account & Info'),
                  const SizedBox(height: 10),

                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.backgroundCard,
                      border: Border.all(color: AppColors.border, width: 1),
                    ),
                    child: Column(
                      children: [
                        _buildRowLink(
                          context,
                          icon: Icons.person_outline,
                          label: 'PROFILE, TIMEZONE & SETTINGS',
                          onTap: () => _open(context, const ProfileScreen()),
                          showDivider: true,
                        ),
                        _buildRowLink(
                          context,
                          icon: Icons.mail_outline,
                          label: 'CONTACT US',
                          onTap: () => _open(context, const ContactUsScreen()),
                          showDivider: true,
                        ),
                        _buildRowLink(
                          context,
                          icon: Icons.privacy_tip_outlined,
                          label: 'PRIVACY POLICY',
                          onTap: () => _open(context, const PrivacyPolicyScreen()),
                          showDivider: true,
                        ),
                        _buildRowLink(
                          context,
                          icon: Icons.description_outlined,
                          label: 'TERMS & CONDITIONS',
                          onTap: () => _open(context, const TermsConditionsScreen()),
                          showDivider: false,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),
                  FutureBuilder<PackageInfo>(
                    future: PackageInfo.fromPlatform(),
                    builder: (_, snap) {
                      final version = snap.data != null
                          ? 'V${snap.data!.version}'
                          : 'V1.0.0';
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CheckeredSquare(size: 12),
                          const SizedBox(width: 8),
                          Text(
                            'BOX BOX • $version',
                            style: AppTypography.monoSmall.copyWith(
                              color: AppColors.textTertiary,
                              fontSize: 10,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridTile(
    BuildContext context, {
    required String index,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accent,
    required VoidCallback onTap,
    String? badgeLabel,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.backgroundCard,
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 3, color: accent),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.backgroundPrimary,
                          border: Border.all(color: AppColors.border, width: 1),
                        ),
                        child: Icon(icon, color: accent, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    '$index  $title',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.titleMedium.copyWith(
                                      fontSize: 13.5,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ),
                                if (badgeLabel != null) ...[
                                  const SizedBox(width: 6),
                                  StitchBadge(
                                    label: badgeLabel,
                                    borderColor: AppColors.tealAccent,
                                    textColor: AppColors.tealAccent,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRowLink(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool showDivider,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          border: showDivider
              ? const Border(bottom: BorderSide(color: AppColors.divider, width: 1))
              : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.textSecondary, size: 19),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppTypography.monoSmall.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 11,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 18),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  Future<void> _launchExternal(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
