import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/common/stitch_primitives.dart';

class WallpapersScreen extends StatelessWidget {
  const WallpapersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: Column(
          children: [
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
                  const StitchBadge(
                    label: 'COMING SOON',
                    borderColor: AppColors.tealAccent,
                    textColor: AppColors.tealAccent,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.backgroundCard,
                      border: Border.all(color: AppColors.borderHighlight, width: 1.5),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Image.asset(
                          'assets/images/hero_f1.png',
                          height: 170,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Text(
                                'TEAM WALLPAPER PACKS',
                                style: AppTypography.headlineMedium.copyWith(
                                  fontSize: 24,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'DROPPING IN THE NEXT UPDATE',
                                style: AppTypography.monoSmall.copyWith(
                                  color: AppColors.tealAccent,
                                  fontSize: 10.5,
                                ),
                              ),
                              const SizedBox(height: 14),
                              const Divider(color: AppColors.divider),
                              const SizedBox(height: 14),
                              Text(
                                'We are curating high-resolution dark-mode livery and circuit wallpapers organized by team and Grand Prix.',
                                textAlign: TextAlign.center,
                                style: AppTypography.bodyMedium.copyWith(
                                  height: 1.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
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
}
