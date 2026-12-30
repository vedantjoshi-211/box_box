import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:permission_handler/permission_handler.dart';
import '../../core/theme/app_theme.dart';
import '../../core/caching/image_cache_manager.dart';
import '../../core/sync/sync_manager.dart';
import '../../core/utils/time_utils.dart';
import '../../data/models/constructor_standing_model.dart';
import '../../data/models/driver_standing_model.dart';
import '../../data/models/meeting_model.dart';
import '../../data/models/session_model.dart';
import '../../models/news_model.dart';
import '../../providers/meeting_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/news_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/standings_provider.dart';
import '../../providers/timezone_provider.dart';
import '../../services/ad_service.dart';
import '../../services/notification_service.dart';
import '../../widgets/banner_ad_widget.dart';
import '../../widgets/common/offline_banner.dart';
import '../../widgets/common/skeleton_loader.dart';
import '../../widgets/common/stitch_primitives.dart';
import '../news/news_detail_screen.dart';
import '../news/news_list_screen.dart';
import '../circuit/circuit_map_viewer_screen.dart';
import '../notifications_screen.dart';
import '../profile/profile_screen.dart';

class HomeTab extends ConsumerStatefulWidget {
  const HomeTab({super.key});

  @override
  ConsumerState<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<HomeTab> {
  late Timer _timer;
  DateTime _now = getAppNow();

  int _lastCheckedMinute = -1;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final now = getAppNow();
      setState(() => _now = now);
      // Auto-rollover Next GP / Countdown if the app stays open across a race end
      if (now.minute != _lastCheckedMinute) {
        _lastCheckedMinute = now.minute;
        final currentRace = ref.read(nextRaceSessionProvider).asData?.value;
        final raceEnd = currentRace?.dateEnd ??
            currentRace?.dateStart?.add(const Duration(hours: 3));
        if (raceEnd != null && now.isAfter(raceEnd)) {
          ref.invalidate(nextMeetingProvider);
          ref.invalidate(nextRaceSessionProvider);
          ref.invalidate(latestSessionProvider);
        }
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkNotificationPermission();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _checkNotificationPermission() async {
    try {
      final settings = await FirebaseMessaging.instance.getNotificationSettings();
      final status = settings.authorizationStatus;
      if (status != AuthorizationStatus.authorized &&
          status != AuthorizationStatus.provisional) {
        bool permanentlyDenied = false;
        try {
          permanentlyDenied = await Permission.notification.isPermanentlyDenied;
        } catch (_) {
          permanentlyDenied = false;
        }
        if (!mounted) return;
        _showPermissionDialog(alreadyDenied: permanentlyDenied);
      }
    } catch (e) {
      debugPrint('⚠️ Error checking notification settings: $e');
    }
  }

  void _showPermissionDialog({bool alreadyDenied = false}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.backgroundCard,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: AppColors.f1Red, width: 2),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero badge icon
              Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.f1Red.withValues(alpha: 0.14),
                    border: Border.all(color: AppColors.f1Red, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.notifications_active_rounded,
                    color: AppColors.f1Red,
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'NEVER MISS LIGHTS OUT',
                textAlign: TextAlign.center,
                style: AppTypography.displayMedium.copyWith(
                  fontSize: 28,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                alreadyDenied
                    ? 'Alerts are currently turned off in system settings. Enable them to stay updated on every session.'
                    : 'Get instant alerts before every session and breaking paddock news.',
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              // Benefit bullets
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.backgroundPrimary,
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Column(
                  children: [
                    _buildAlertBenefitRow(Icons.flag_rounded, '10 min before Race, Quali & Sprint'),
                    const SizedBox(height: 8),
                    _buildAlertBenefitRow(Icons.bolt_rounded, 'Breaking F1 news & driver updates'),
                    const SizedBox(height: 8),
                    _buildAlertBenefitRow(Icons.tune_rounded, 'Mute or change anytime in Settings'),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              // Dominant full-width primary CTA
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.f1Red,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                  ),
                  icon: Icon(
                    alreadyDenied ? Icons.settings_rounded : Icons.notifications_active_rounded,
                    size: 19,
                  ),
                  label: Text(
                    alreadyDenied ? 'OPEN SETTINGS' : 'ALLOW NOTIFICATIONS',
                    style: AppTypography.labelLarge.copyWith(
                      color: Colors.white,
                      letterSpacing: 1.4,
                      fontSize: 13.5,
                    ),
                  ),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    if (alreadyDenied) {
                      openAppSettings();
                    } else {
                      try {
                        final settings = await FirebaseMessaging.instance.requestPermission(
                          alert: true,
                          badge: true,
                          sound: true,
                        );
                        if (settings.authorizationStatus == AuthorizationStatus.authorized ||
                            settings.authorizationStatus == AuthorizationStatus.provisional) {
                          NotificationService.instance.registerToken();
                          FirebaseMessaging.instance.subscribeToTopic('all_users').catchError((_) {});
                        }
                      } catch (e) {
                        debugPrint('⚠️ Error requesting notification permission: $e');
                      }
                    }
                  },
                ),
              ),
              const SizedBox(height: 6),
              // Subtle secondary dismiss link (kept accessible & Play-Store compliant)
              Center(
                child: TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    'Not now',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textTertiary,
                      fontSize: 11,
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

  Widget _buildAlertBenefitRow(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, color: AppColors.racingGold, size: 15),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textPrimary,
              fontSize: 11.5,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _refreshAll() async {
    await SyncManager.instance.syncAll(force: true, reason: 'home_pull_refresh');
  }

  @override
  Widget build(BuildContext context) {
    final nextMeetingAsync = ref.watch(nextMeetingProvider);
    final meetingsAsync = ref.watch(meetingsProvider);
    final allSessionsAsync = ref.watch(allSessionsProvider);
    final nextRaceAsync = ref.watch(nextRaceSessionProvider);
    final driverStandingsAsync = ref.watch(driverStandingsProvider);
    final constructorStandingsAsync = ref.watch(constructorStandingsProvider);
    final newsAsync = ref.watch(newsProvider('all'));
    final timezone = ref.watch(timezoneProvider);
    final unreadCount = ref.watch(unreadCountProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(unreadCount),
            const OfflineBanner(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshAll,
                color: AppColors.f1Red,
                backgroundColor: AppColors.backgroundCard,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  children: [
                    // 1. UPCOMING GRAND PRIX CENTERPIECE
                    _buildNextGpCard(
                      nextMeetingAsync: nextMeetingAsync,
                      meetingsAsync: meetingsAsync,
                      allSessionsAsync: allSessionsAsync,
                      nextRaceAsync: nextRaceAsync,
                      timezone: timezone,
                    ),

                    const SizedBox(height: 24),

                    // 2. DRIVER STANDINGS (TOP 3)
                    StitchSectionHeader(
                      title: 'Driver Standings',
                      actionLabel: 'Full Tower →',
                      onActionTap: () {
                        AdService.instance.showForStandings(
                          onComplete: () {
                            if (!mounted) return;
                            ref.read(standingsTabProvider.notifier).setTab(0);
                            ref.read(selectedTabProvider.notifier).setTab(2);
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    _buildDriverStandingsTower(driverStandingsAsync),

                    const SizedBox(height: 20),

                    // Inline banner ad between Driver Standings and Constructors
                    const Center(child: BannerAdWidget()),

                    const SizedBox(height: 20),

                    // 3. CONSTRUCTORS (TOP 3)
                    StitchSectionHeader(
                      title: 'Constructors',
                      actionLabel: 'Compare →',
                      onActionTap: () {
                        AdService.instance.showForStandings(
                          onComplete: () {
                            if (!mounted) return;
                            ref.read(standingsTabProvider.notifier).setTab(1);
                            ref.read(selectedTabProvider.notifier).setTab(2);
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    _buildConstructorsBars(constructorStandingsAsync),

                    const SizedBox(height: 24),

                    // 4. LATEST RESULT
                    _buildLatestResultSection(
                      driverStandingsAsync: driverStandingsAsync,
                      meetingsAsync: meetingsAsync,
                    ),

                    const SizedBox(height: 24),

                    // 5. PADDOCK WIRE (NEWS)
                    StitchSectionHeader(
                      title: 'Paddock Wire',
                      actionLabel: 'All Stories →',
                      onActionTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const NewsListScreen()),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    _buildPaddockWire(newsAsync),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Top header bar matched seamlessly to `logo.png` pure `#000000` background.
  /// Bigger crisp BOX BOX logo + compact sharp Timezone Selector + Alerts + Profile.
  Widget _buildHeader(int unreadCount) {
    final timezone = ref.watch(timezoneProvider);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.black,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 2),
        ),
      ),
      child: Row(
        children: [
          Flexible(
            child: Image.asset(
              'assets/images/logo.png',
              height: 34,
              fit: BoxFit.contain,
              alignment: Alignment.centerLeft,
            ),
          ),
          const SizedBox(width: 8),
          // Timezone selector button
          GestureDetector(
            onTap: _showTimezonePicker,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 9),
              decoration: BoxDecoration(
                color: AppColors.backgroundCard,
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.public,
                    color: AppColors.racingGold,
                    size: 15,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    timezone.displayName.toUpperCase(),
                    style: AppTypography.monoSmall.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 10.5,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.textSecondary,
                    size: 15,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          StitchIconButton(
            icon: Icons.notifications_outlined,
            tooltip: 'Race Alerts',
            badgeCount: unreadCount,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
          ),
          const SizedBox(width: 6),
          StitchIconButton(
            icon: Icons.person_outline,
            tooltip: 'Profile',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Sharp 0px Stitch bottom sheet for switching app-wide session timezone
  void _showTimezonePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.backgroundCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: AppColors.border, width: 1.5),
      ),
      builder: (ctx) {
        return Consumer(
          builder: (context, ref, _) {
            final current = ref.watch(timezoneProvider);
            final nowUtc = getAppNow();
            return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      border: Border(
                        bottom: BorderSide(color: AppColors.border, width: 1.5),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.public, color: AppColors.racingGold, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'SELECT TIMEZONE',
                              style: AppTypography.headlineSmall.copyWith(fontSize: 20),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(ctx),
                          child: const Icon(Icons.close, color: AppColors.textSecondary, size: 20),
                        ),
                      ],
                    ),
                  ),
                  ...AppTimezone.values.map((tz) {
                    final selected = tz == current;
                    final preview = formatDateTimeInZone(nowUtc, tz, 'EEE HH:mm');
                    return InkWell(
                      onTap: () {
                        ref.read(timezoneProvider.notifier).setTimezone(tz);
                        Navigator.pop(ctx);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.f1Red.withValues(alpha: 0.14)
                              : Colors.transparent,
                          border: const Border(
                            bottom: BorderSide(color: AppColors.divider, width: 1),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 4,
                              height: 24,
                              color: selected ? AppColors.f1Red : Colors.transparent,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tz.displayName.toUpperCase(),
                                    style: AppTypography.titleMedium.copyWith(
                                      color: selected ? Colors.white : AppColors.textPrimary,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    tz.tzName ?? 'Device local timezone',
                                    style: AppTypography.monoSmall.copyWith(
                                      color: AppColors.textSecondary,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              preview.toUpperCase(),
                              style: AppTypography.monoSmall.copyWith(
                                color: selected ? AppColors.racingGold : AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Icon(
                              selected ? Icons.check_box : Icons.check_box_outline_blank,
                              color: selected ? AppColors.f1Red : AppColors.textTertiary,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// 1. Upcoming Grand Prix Centerpiece Card (2px racing red border)
  Widget _buildNextGpCard({
    required AsyncValue<MeetingModel?> nextMeetingAsync,
    required AsyncValue<List<MeetingModel>> meetingsAsync,
    required AsyncValue<List<SessionModel>> allSessionsAsync,
    required AsyncValue<SessionModel?> nextRaceAsync,
    required AppTimezone timezone,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        border: Border.all(color: AppColors.f1Red, width: 2),
      ),
      child: nextMeetingAsync.when(
        loading: () => const SizedBox(
          height: 290,
          child: Center(child: CircularProgressIndicator(color: AppColors.f1Red)),
        ),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Icon(Icons.error_outline, color: AppColors.f1Red, size: 32),
              const SizedBox(height: 10),
              Text(
                'UNABLE TO LOAD GRAND PRIX',
                style: AppTypography.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                e.toString(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: _refreshAll,
                child: const Text('RETRY'),
              ),
            ],
          ),
        ),
        data: (meeting) {
          if (meeting == null) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'NO UPCOMING GRAND PRIX DATA',
                  style: AppTypography.headlineSmall,
                ),
              ),
            );
          }

          // Compute round number
          final allMeetings = (meetingsAsync.value ?? [])
              .where((m) => !m.meetingName.toLowerCase().contains('testing'))
              .toList();
          final totalRounds = allMeetings.isEmpty ? 24 : allMeetings.length;
          final idx = allMeetings.indexWhere((m) => m.meetingKey == meeting.meetingKey);
          final roundLabel = idx >= 0
              ? 'R${pad2(idx + 1)} / $totalRounds'
              : 'R-- / $totalRounds';

          // Filter sessions for this meeting
          final sessions = (allSessionsAsync.value ?? [])
              .where((s) => s.meetingKey == meeting.meetingKey)
              .toList()
            ..sort((a, b) => (a.dateStart ?? DateTime(0)).compareTo(b.dateStart ?? DateTime(0)));

          SessionModel? raceSession = nextRaceAsync.value;
          if (raceSession == null && sessions.isNotEmpty) {
            raceSession = sessions.lastWhere(
              (s) => s.sessionName.toLowerCase().contains('race'),
              orElse: () => sessions.last,
            );
          }

          final targetDate = raceSession?.dateStart ?? meeting.dateStart;
          final remaining = targetDate != null && targetDate.isAfter(_now)
              ? targetDate.difference(_now)
              : Duration.zero;
          final isLive = sessions.any((s) => s.isLive);

          // Date range text
          String dateRange = 'TBD';
          if (meeting.dateStart != null && meeting.dateEnd != null) {
            final start = formatDateTimeInZone(meeting.dateStart!, timezone, 'MMM dd');
            final end = formatDateTimeInZone(meeting.dateEnd!, timezone, 'dd');
            final yr = formatDateTimeInZone(meeting.dateStart!, timezone, 'yyyy');
            dateRange = '$start – $end // $yr';
          } else if (meeting.dateStart != null) {
            dateRange = formatDateTimeInZone(meeting.dateStart!, timezone, 'MMM dd // yyyy');
          }

          final startTimeStr = targetDate != null
              ? formatDateTimeInZone(targetDate, timezone, 'EEE HH:mm')
              : 'TBD';

          final tzLabel = timezone == AppTimezone.local ? 'LOCAL' : timezone.name.toUpperCase();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top telemetry bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: const BoxDecoration(
                  color: AppColors.backgroundElevated,
                  border: Border(
                    bottom: BorderSide(color: AppColors.border, width: 1),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        StitchBadge(
                          label: isLive ? 'LIVE NOW' : 'NEXT GP',
                          borderColor: AppColors.f1Red,
                          dotColor: AppColors.f1Red,
                        ),
                        const SizedBox(width: 6),
                        StitchBadge(
                          label: roundLabel,
                          borderColor: AppColors.border,
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          '${countryFlagEmoji(meeting.countryCode)} ${meeting.countryCode.isNotEmpty ? meeting.countryCode.toUpperCase() : ''}',
                          style: AppTypography.monoSmall.copyWith(
                            color: AppColors.textPrimary,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const CheckeredSquare(size: 16),
                      ],
                    ),
                  ],
                ),
              ),

              // Main card body
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Date + GP Title + Circuit Vector Outline
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                dateRange.toUpperCase(),
                                style: AppTypography.monoSmall.copyWith(
                                  color: AppColors.racingGold,
                                  fontSize: 10.5,
                                  letterSpacing: 0.7,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                meeting.meetingName.toUpperCase(),
                                style: AppTypography.displayLarge.copyWith(
                                  fontSize: 34,
                                  height: 0.96,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                meeting.circuitShortName.isNotEmpty
                                    ? '${meeting.circuitShortName.toUpperCase()} • ${meeting.location.toUpperCase()}'
                                    : meeting.countryName.toUpperCase(),
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.textSecondary,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: () {
                            CircuitMapViewerScreen.open(
                              context,
                              seed:
                                  '${meeting.circuitShortName} ${meeting.location} ${meeting.meetingName} ${meeting.countryName}',
                              title: meeting.meetingName,
                              subtitle: meeting.circuitShortName.isNotEmpty
                                  ? '${meeting.circuitShortName} • ${meeting.location}, ${meeting.countryName}'
                                  : meeting.countryName,
                              badgeLabel: roundLabel,
                              dateLabel: dateRange,
                              countryCode: meeting.countryCode,
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.backgroundPrimary,
                              border: Border.all(color: AppColors.border, width: 1),
                            ),
                            child: Stack(
                              children: [
                                CircuitVectorMark(
                                  seed:
                                      '${meeting.circuitShortName} ${meeting.location} ${meeting.meetingName} ${meeting.countryName}',
                                  width: 108,
                                  height: 70,
                                ),
                                const Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Icon(
                                    Icons.open_in_full,
                                    size: 12,
                                    color: AppColors.racingGold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // Lights Out Countdown header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isLive ? 'SESSION IN PROGRESS' : 'LIGHTS OUT COUNTDOWN',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.textSecondary,
                            letterSpacing: 1.0,
                          ),
                        ),
                        GestureDetector(
                          onTap: _showTimezonePicker,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$startTimeStr $tzLabel'.toUpperCase(),
                                style: AppTypography.monoSmall.copyWith(
                                  color: AppColors.racingGold,
                                  fontSize: 10,
                                ),
                              ),
                              const SizedBox(width: 3),
                              const Icon(
                                Icons.keyboard_arrow_down,
                                size: 13,
                                color: AppColors.racingGold,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // 4 sharp countdown boxes (SEC box bordered red!)
                    Row(
                      children: [
                        _buildCountdownCell(pad2(remaining.inDays), 'DAYS', false),
                        const SizedBox(width: 6),
                        _buildCountdownCell(pad2(remaining.inHours % 24), 'HRS', false),
                        const SizedBox(width: 6),
                        _buildCountdownCell(pad2(remaining.inMinutes % 60), 'MIN', false),
                        const SizedBox(width: 6),
                        _buildCountdownCell(pad2(remaining.inSeconds % 60), 'SEC', true),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Primary red sharp CTA button → redirects to Calendar & opens this weekend!
                    SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.f1Red,
                          foregroundColor: AppColors.textOnRed,
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                          elevation: 0,
                        ),
                        onPressed: () {
                          ref
                              .read(calendarFocusMeetingProvider.notifier)
                              .focus(meeting.meetingKey);
                          ref.read(selectedTabProvider.notifier).setTab(1);
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'OPEN WEEKEND HUB',
                              style: AppTypography.labelLarge.copyWith(
                                color: Colors.white,
                                letterSpacing: 1.3,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, size: 17),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCountdownCell(String value, String label, bool highlight) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.backgroundPrimary,
          border: Border.all(
            color: highlight ? AppColors.f1Red : AppColors.border,
            width: highlight ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: AppTypography.countdownNumber.copyWith(
                color: highlight ? AppColors.f1Red : AppColors.textPrimary,
                fontSize: 22,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                fontSize: 9,
                color: highlight ? AppColors.textPrimary : AppColors.textTertiary,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 2. Driver Standings Top 3 Tower
  Widget _buildDriverStandingsTower(AsyncValue<List<DriverStandingModel>> standingsAsync) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: standingsAsync.when(
        loading: () => const SizedBox(
          height: 150,
          child: Center(child: CircularProgressIndicator(color: AppColors.f1Red, strokeWidth: 2)),
        ),
        error: (_, __) => Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('STANDINGS UNAVAILABLE', style: AppTypography.monoSmall),
              TextButton(
                onPressed: () => ref.invalidate(driverStandingsProvider),
                child: const Text('RETRY'),
              ),
            ],
          ),
        ),
        data: (drivers) {
          if (drivers.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(18),
              child: Text('NO STANDINGS DATA YET', style: AppTypography.monoSmall),
            );
          }

          final top3 = drivers.take(3).toList();
          final leaderPts = parsePts(top3.first.points);
          final isPreSeason = leaderPts <= 0;

          return Column(
            children: [
              // Table header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: const BoxDecoration(
                  color: AppColors.backgroundElevated,
                  border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
                ),
                child: Row(
                  children: [
                    SizedBox(width: 34, child: Text('POS', style: _tableHeaderStyle())),
                    Expanded(
                      child: Text(
                        isPreSeason
                            ? 'DRIVER • ${getActiveSeasonYear()} PRE-SEASON'
                            : 'DRIVER',
                        style: _tableHeaderStyle(),
                      ),
                    ),
                    SizedBox(
                      width: 52,
                      child: Text(
                        isPreSeason ? 'NO.' : 'GAP',
                        textAlign: TextAlign.right,
                        style: _tableHeaderStyle(),
                      ),
                    ),
                    SizedBox(
                      width: 48,
                      child: Text('PTS', textAlign: TextAlign.right, style: _tableHeaderStyle()),
                    ),
                  ],
                ),
              ),
              ...top3.asMap().entries.map((entry) {
                final i = entry.key;
                final d = entry.value;
                final pts = parsePts(d.points);
                final gapStr = isPreSeason
                    ? '#${d.permanentNumber}'
                    : formatPointsGap(leaderPts, pts);
                final teamColor = getF1TeamColor(d.constructorId.isNotEmpty ? d.constructorId : d.constructorName);
                final initial = d.givenName.isNotEmpty ? '${d.givenName[0]}. ' : '';

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  decoration: BoxDecoration(
                    border: i < top3.length - 1
                        ? const Border(bottom: BorderSide(color: AppColors.divider, width: 1))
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
                            color: (!isPreSeason && i == 0)
                                ? AppColors.racingGold
                                : AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Container(width: 3, height: 28, color: teamColor),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$initial${d.familyName}'.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.titleMedium.copyWith(
                                fontSize: 13.5,
                                letterSpacing: 0.4,
                              ),
                            ),
                            Text(
                              '${d.constructorName} • #${d.permanentNumber}${(int.tryParse(d.wins) ?? 0) > 0 ? ' • ${d.wins}W' : ''}'.toUpperCase(),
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
                          style: AppTypography.monoMedium.copyWith(
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  TextStyle _tableHeaderStyle() => AppTypography.monoSmall.copyWith(
        fontSize: 9.5,
        color: AppColors.textTertiary,
        letterSpacing: 0.8,
      );

  /// 3. Constructors Top 3 Progress Bars
  Widget _buildConstructorsBars(AsyncValue<List<ConstructorStandingModel>> constructorsAsync) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: constructorsAsync.when(
        loading: () => const SizedBox(
          height: 120,
          child: Center(child: CircularProgressIndicator(color: AppColors.f1Red, strokeWidth: 2)),
        ),
        error: (_, __) => Padding(
          padding: const EdgeInsets.all(16),
          child: Text('CONSTRUCTORS UNAVAILABLE', style: AppTypography.monoSmall),
        ),
        data: (teams) {
          if (teams.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(18),
              child: Text('NO CONSTRUCTOR DATA YET', style: AppTypography.monoSmall),
            );
          }

          final top3 = teams.take(3).toList();
          final rawMax = parsePts(top3.first.points);
          final isPreSeason = rawMax <= 0;
          final maxPts = rawMax.clamp(1.0, double.infinity);

          return Column(
            children: top3.asMap().entries.map((entry) {
              final i = entry.key;
              final t = entry.value;
              final pts = parsePts(t.points);
              final ratio = isPreSeason ? 0.1 : (pts / maxPts).clamp(0.05, 1.0);
              final teamColor = getF1TeamColor(
                t.constructorId.isNotEmpty ? t.constructorId : t.name,
              );
              final barColor = isPreSeason
                  ? teamColor
                  : i == 0
                      ? AppColors.racingGold
                      : i == 1
                          ? AppColors.f1Red
                          : AppColors.textPrimary;

              return Container(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                decoration: BoxDecoration(
                  border: i < top3.length - 1
                      ? const Border(bottom: BorderSide(color: AppColors.divider, width: 1))
                      : null,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          isPreSeason
                              ? '—'
                              : pad2(int.tryParse(t.position) ?? (i + 1)),
                          style: AppTypography.monoMedium.copyWith(
                            color: (!isPreSeason && i == 0)
                                ? AppColors.racingGold
                                : AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  t.name.toUpperCase(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.titleMedium.copyWith(fontSize: 13.5),
                                ),
                              ),
                              if ((int.tryParse(t.wins) ?? 0) > 0) ...[
                                const SizedBox(width: 8),
                                Text(
                                  '${t.wins}W',
                                  style: AppTypography.monoSmall.copyWith(
                                    color: AppColors.textTertiary,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Text(
                          '${t.points} PTS',
                          style: AppTypography.monoMedium.copyWith(fontSize: 12.5),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LayoutBuilder(
                      builder: (_, constraints) => Container(
                        height: 5,
                        width: constraints.maxWidth,
                        color: AppColors.backgroundElevated,
                        alignment: Alignment.centerLeft,
                        child: Container(
                          height: 5,
                          width: constraints.maxWidth * ratio,
                          color: barColor,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  /// 4. Latest Result Snapshot
  Widget _buildLatestResultSection({
    required AsyncValue<List<DriverStandingModel>> driverStandingsAsync,
    required AsyncValue<List<MeetingModel>> meetingsAsync,
  }) {
    final completed = (meetingsAsync.value ?? [])
        .where((m) =>
            !m.meetingName.toLowerCase().contains('testing') &&
            (m.dateEnd ?? m.dateStart)?.isBefore(_now) == true)
        .toList();
    final lastGp = completed.isNotEmpty ? completed.last : null;
    final drivers = driverStandingsAsync.value ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'LATEST RESULT',
              style: AppTypography.headlineMedium.copyWith(fontSize: 22),
            ),
            if (lastGp != null)
              Text(
                'R${pad2(completed.length)} // ${lastGp.countryName.toUpperCase()}',
                style: AppTypography.monoSmall.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () {
            AdService.instance.showForResults(
              onComplete: () {
                if (!mounted) return;
                ref.read(selectedTabProvider.notifier).setTab(3);
              },
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.backgroundCard,
              border: Border.all(color: AppColors.border, width: 1),
            ),
            child: drivers.length >= 3 && parsePts(drivers[0].points) > 0
                ? Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'CHAMPIONSHIP LEADER',
                                    style: AppTypography.monoSmall.copyWith(
                                      color: AppColors.racingGold,
                                      fontSize: 9.5,
                                      letterSpacing: 0.7,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${drivers[0].givenName} ${drivers[0].familyName}'.toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.headlineSmall.copyWith(fontSize: 21),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${drivers[0].points} PTS',
                                  style: AppTypography.monoMedium.copyWith(
                                    color: AppColors.racingGold,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  '${drivers[0].wins}W • ${drivers[0].constructorName.toUpperCase()}',
                                  style: AppTypography.monoSmall.copyWith(
                                    fontSize: 9.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        decoration: const BoxDecoration(
                          color: AppColors.backgroundElevated,
                          border: Border(top: BorderSide(color: AppColors.border, width: 1)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'P2  ${drivers[1].familyName.toUpperCase()}  ${drivers[1].points}P',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.monoSmall.copyWith(fontSize: 10),
                              ),
                            ),
                            Container(width: 1, height: 14, color: AppColors.border),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'P3  ${drivers[2].familyName.toUpperCase()}  ${drivers[2].points}P',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.monoSmall.copyWith(fontSize: 10),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${getActiveSeasonYear()} PRE-SEASON',
                                style: AppTypography.monoSmall.copyWith(
                                  color: AppColors.racingGold,
                                  fontSize: 9.5,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                lastGp != null
                                    ? '${lastGp.meetingName.toUpperCase()} — VIEW RESULTS'
                                    : 'RESULTS UPDATE LIVE AFTER ROUND 1',
                                style: AppTypography.monoSmall.copyWith(
                                  color: AppColors.textPrimary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: AppColors.racingGold, size: 20),
                      ],
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  /// 5. Paddock Wire (Featured News Story + Secondary Story Cards)
  Widget _buildPaddockWire(AsyncValue<List<NewsModel>> newsAsync) {
    return newsAsync.when(
      loading: () => const StitchSkeletonCard(height: 220),
      error: (_, __) => GestureDetector(
        onTap: () => ref.invalidate(newsProvider('all')),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.backgroundCard,
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Image.asset(
                'assets/images/hero_f1.png',
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'PADDOCK WIRE RECONNECTING — TAP TO RETRY',
                        style: AppTypography.monoSmall.copyWith(color: AppColors.racingGold),
                      ),
                    ),
                    const Icon(Icons.refresh, color: AppColors.racingGold, size: 18),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      data: (articles) {
        if (articles.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.backgroundCard,
              border: Border.all(color: AppColors.border, width: 1),
            ),
            child: Text('NO PADDOCK STORIES YET', style: AppTypography.monoSmall),
          );
        }

        final featured = articles.first;
        final secondary = articles.skip(1).take(2).toList();

        return Column(
          children: [
            // Featured story card (matches Stitch wet carbon F1 card)
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => NewsDetailScreen(news: featured)),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.backgroundCard,
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: const BoxDecoration(
                        color: AppColors.backgroundElevated,
                        border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            featured.category.toUpperCase(),
                            style: AppTypography.monoSmall.copyWith(
                              color: AppColors.racingGold,
                              fontSize: 10,
                            ),
                          ),
                          Text(
                            timeago.format(featured.createdAt).toUpperCase(),
                            style: AppTypography.monoSmall.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (featured.imageUrl != null && featured.imageUrl!.isNotEmpty)
                      CachedNetworkImage(
                        imageUrl: featured.imageUrl!,
                        cacheManager: BoxBoxImageCache.mediaCache,
                        height: 175,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          height: 175,
                          color: AppColors.backgroundElevated,
                          child: const Center(
                            child: CircularProgressIndicator(color: AppColors.f1Red, strokeWidth: 2),
                          ),
                        ),
                        errorWidget: (_, __, ___) => Image.asset(
                          'assets/images/hero_f1.png',
                          height: 175,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      Image.asset(
                        'assets/images/hero_f1.png',
                        height: 175,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            featured.title.toUpperCase(),
                            style: AppTypography.headlineSmall.copyWith(
                              fontSize: 20,
                              height: 1.08,
                            ),
                          ),
                          if (featured.summary.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              featured.summary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Secondary story rows
            ...secondary.map((article) {
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => NewsDetailScreen(news: article)),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundCard,
                      border: Border.all(color: AppColors.border, width: 1),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${article.category} • ${timeago.format(article.createdAt)}'.toUpperCase(),
                                style: AppTypography.monoSmall.copyWith(
                                  color: AppColors.racingGold,
                                  fontSize: 9.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                article.title.toUpperCase(),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.titleMedium.copyWith(
                                  fontSize: 13.5,
                                  height: 1.25,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.chevron_right,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}
