import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/navigation_provider.dart';
import '../../services/ad_service.dart';
import '../../services/in_app_update_service.dart';
import '../race/race_weekend_screen.dart';
import '../schedule/schedule_screen.dart';
import '../standings/standings_screen.dart';
import '../paddock/paddock_screen.dart';
import '_home_tab.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        InAppUpdateService.instance.checkForUpdate(context);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      InAppUpdateService.instance.checkForUpdate(context);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null && args.containsKey('tabIndex')) {
        final tabIndex = (args['tabIndex'] as int).clamp(0, 4);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ref.read(selectedTabProvider.notifier).setTab(tabIndex);
          }
        });
      }
      _initialized = true;
      AdService.instance.preloadInterstitialAd();
    }
  }

  List<Widget> get _screens => const [
    HomeTab(),
    ScheduleScreen(),
    StandingsScreen(),
    RaceWeekendScreen(),
    PaddockScreen(),
  ];

  void _onItemTapped(int index) {
    final current = ref.read(selectedTabProvider);
    HapticFeedback.lightImpact();
    if (index == 2 && current != 2) {
      AdService.instance.showForStandings(onComplete: () {
        if (mounted) {
          ref.read(selectedTabProvider.notifier).setTab(2);
        }
      });
    } else if (index == 3 && current != 3) {
      AdService.instance.showForResults(onComplete: () {
        if (mounted) {
          ref.read(selectedTabProvider.notifier).setTab(3);
        }
      });
    } else {
      ref.read(selectedTabProvider.notifier).setTab(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = ref.watch(selectedTabProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemOverlayStyle,
      child: Scaffold(
        backgroundColor: AppColors.backgroundPrimary,
        body: IndexedStack(
          index: selectedIndex,
          children: _screens,
        ),
        bottomNavigationBar: _buildBottomNav(selectedIndex),
      ),
    );
  }

  /// Sharp 5-column Stitch motorsport navigation bar
  /// Active tab: solid racing red `#E10600` fill, crisp white icon & uppercase label.
  Widget _buildBottomNav(int selectedIndex) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.backgroundPrimary,
        border: Border(
          top: BorderSide(color: AppColors.border, width: 2),
        ),
      ),
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: SizedBox(
        height: 58,
        child: Row(
          children: [
            _buildNavItem(
              index: 0,
              selectedIndex: selectedIndex,
              icon: Icons.home_outlined,
              activeIcon: Icons.home,
              label: 'HOME',
            ),
            _buildNavItem(
              index: 1,
              selectedIndex: selectedIndex,
              icon: Icons.calendar_month_outlined,
              activeIcon: Icons.calendar_month,
              label: 'CALENDAR',
            ),
            _buildNavItem(
              index: 2,
              selectedIndex: selectedIndex,
              icon: Icons.leaderboard_outlined,
              activeIcon: Icons.leaderboard,
              label: 'STANDINGS',
            ),
            _buildNavItem(
              index: 3,
              selectedIndex: selectedIndex,
              icon: Icons.flag_outlined,
              activeIcon: Icons.flag,
              label: 'RESULTS',
            ),
            _buildNavItem(
              index: 4,
              selectedIndex: selectedIndex,
              icon: Icons.workspaces_outlined,
              activeIcon: Icons.workspaces,
              label: 'PADDOCK',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required int selectedIndex,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    final isSelected = selectedIndex == index;
    return Expanded(
      child: Material(
        color: isSelected ? AppColors.f1Red : AppColors.backgroundPrimary,
        child: InkWell(
          onTap: () => _onItemTapped(index),
          splashColor: AppColors.f1Red.withValues(alpha: 0.25),
          highlightColor: AppColors.backgroundElevated,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? activeIcon : icon,
                color: isSelected
                    ? AppColors.textOnRed
                    : AppColors.textSecondary,
                size: 20,
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Text(
                    label,
                    maxLines: 1,
                    style: AppTypography.labelSmall.copyWith(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                      color: isSelected
                          ? AppColors.textOnRed
                          : AppColors.textSecondary,
                    ),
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
