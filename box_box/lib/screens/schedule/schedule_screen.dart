import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/sync/sync_manager.dart';
import '../../core/utils/time_utils.dart';
import '../../data/models/meeting_model.dart';
import '../../data/models/session_model.dart';
import '../../providers/meeting_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/timezone_provider.dart';
import '../../widgets/common/offline_banner.dart';
import '../../widgets/common/skeleton_loader.dart';
import '../../widgets/common/stitch_primitives.dart';
import '../circuit/circuit_map_viewer_screen.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  final Set<int> _expandedKeys = <int>{};
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _cardKeys = {};
  bool _initialAutoScrollDone = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleMeeting(int meetingKey) {
    setState(() {
      if (_expandedKeys.contains(meetingKey)) {
        _expandedKeys.remove(meetingKey);
      } else {
        _expandedKeys.add(meetingKey);
      }
    });
  }

  /// Smoothly scrolls the Calendar straight to the target race card.
  /// Because all ~24 cards are mounted in a Column inside SingleChildScrollView,
  /// every card's GlobalKey context is guaranteed to exist.
  void _scrollToMeeting(int meetingKey, {bool expand = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (expand) {
        setState(() => _expandedKeys.add(meetingKey));
      }
      // Wait one extra frame if expansion changed card layout
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final ctx = _cardKeys[meetingKey]?.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
            alignment: 0.05,
          );
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final meetingsAsync = ref.watch(meetingsProvider);
    final nextMeetingAsync = ref.watch(nextMeetingProvider);
    final allSessionsAsync = ref.watch(allSessionsProvider);
    final timezone = ref.watch(timezoneProvider);
    final activeYear = getActiveSeasonYear();
    final now = getAppNow();

    // Auto-scroll straight to the upcoming race every time the user switches to Calendar tab
    ref.listen<int>(selectedTabProvider, (prev, next) {
      if (next == 1 && prev != 1) {
        final focused = ref.read(calendarFocusMeetingProvider);
        final target = focused ?? ref.read(nextMeetingProvider).value?.meetingKey;
        if (target != null) {
          _scrollToMeeting(target, expand: focused != null);
          if (focused != null) {
            ref.read(calendarFocusMeetingProvider.notifier).focus(null);
          }
        }
      }
    });

    // Also handle focus requests fired directly from Home's "OPEN WEEKEND HUB" button
    ref.listen<int?>(calendarFocusMeetingProvider, (_, focusedKey) {
      if (focusedKey != null) {
        _scrollToMeeting(focusedKey, expand: true);
        ref.read(calendarFocusMeetingProvider.notifier).focus(null);
      }
    });

    // On first data load, scroll straight to the upcoming race card
    final nextMeetingVal = nextMeetingAsync.value;
    if (!_initialAutoScrollDone && nextMeetingVal != null) {
      _initialAutoScrollDone = true;
      final focused = ref.read(calendarFocusMeetingProvider);
      _scrollToMeeting(
        focused ?? nextMeetingVal.meetingKey,
        expand: focused != null,
      );
      if (focused != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ref.read(calendarFocusMeetingProvider.notifier).focus(null);
          }
        });
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFF070709),
      body: SafeArea(
        child: Column(
          children: [
            // Sharp high-contrast top bar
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
                          '$activeYear FULL SCHEDULE',
                          style: AppTypography.monoSmall.copyWith(
                            color: AppColors.racingGold,
                            fontSize: 10.5,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'SEASON CALENDAR',
                          style: AppTypography.displayMedium.copyWith(
                            fontSize: 32,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  meetingsAsync.when(
                    data: (all) {
                      final races = all
                          .where((m) => !m.meetingName.toLowerCase().contains('testing'))
                          .toList();
                      final completed = races
                          .where((m) => (m.dateEnd ?? m.dateStart)?.isBefore(now) == true)
                          .length;
                      return StitchBadge(
                        label: '$completed/${races.length} DONE',
                        borderColor: AppColors.borderHighlight,
                        textColor: Colors.white,
                        backgroundColor: AppColors.backgroundCard,
                      );
                    },
                    loading: () => const StitchBadge(label: 'LOADING'),
                    error: (_, __) => const StitchBadge(
                      label: 'OFFLINE',
                      borderColor: AppColors.f1Red,
                    ),
                  ),
                  const SizedBox(width: 8),
                  StitchIconButton(
                    icon: Icons.refresh,
                    tooltip: 'Refresh Calendar',
                    onTap: () {
                      SyncManager.instance.syncAll(force: true, reason: 'calendar_btn');
                    },
                  ),
                ],
              ),
            ),

            const OfflineBanner(),

            // Clear interaction hint bar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                color: Color(0xFF101013),
                border: Border(
                  bottom: BorderSide(color: AppColors.divider, width: 1),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.touch_app_outlined,
                    size: 14,
                    color: AppColors.racingGold,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'TAP CARD FOR SCHEDULE • TAP MAP FOR FULLSCREEN ZOOM',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.monoSmall.copyWith(
                        color: const Color(0xFFD0CEC9),
                        fontSize: 9.2,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // All Rounds List (SingleChildScrollView + Column guarantees exact auto-scroll to any round!)
            Expanded(
              child: meetingsAsync.when(
                loading: () => ListView.separated(
                  padding: const EdgeInsets.all(14),
                  itemCount: 4,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (_, __) => const StitchSkeletonCard(height: 120),
                ),
                error: (error, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, color: AppColors.f1Red, size: 40),
                        const SizedBox(height: 12),
                        Text(
                          'FAILED TO LOAD CALENDAR',
                          style: AppTypography.headlineSmall.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          error.toString(),
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySmall.copyWith(
                            color: const Color(0xFFC5C3BE),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            _initialAutoScrollDone = false;
                            ref.invalidate(meetingsProvider);
                            ref.invalidate(allSessionsProvider);
                          },
                          child: const Text('RETRY'),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (allMeetings) {
                  final raceMeetings = allMeetings
                      .where((m) => !m.meetingName.toLowerCase().contains('testing'))
                      .toList();
                  final nextMeeting = nextMeetingAsync.value;
                  final allSessions = allSessionsAsync.value ?? [];

                  if (raceMeetings.isEmpty) {
                    return Center(
                      child: Text(
                        'NO GRAND PRIX ROUNDS AVAILABLE',
                        style: AppTypography.monoSmall.copyWith(color: Colors.white),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      await SyncManager.instance.syncAll(
                        force: true,
                        reason: 'calendar_pull_refresh',
                      );
                    },
                    color: AppColors.f1Red,
                    backgroundColor: AppColors.backgroundCard,
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
                      child: Column(
                        children: List.generate(raceMeetings.length, (index) {
                          final meeting = raceMeetings[index];
                          _cardKeys.putIfAbsent(meeting.meetingKey, GlobalKey.new);

                          final isNext = nextMeeting?.meetingKey == meeting.meetingKey;
                          final end = meeting.dateEnd ?? meeting.dateStart;
                          final isDone = end != null && end.isBefore(now) && !isNext;
                          final sessions = allSessions
                              .where((s) => s.meetingKey == meeting.meetingKey)
                              .toList()
                            ..sort((a, b) => (a.dateStart ?? DateTime(0))
                                .compareTo(b.dateStart ?? DateTime(0)));

                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: index < raceMeetings.length - 1 ? 14 : 0,
                            ),
                            child: KeyedSubtree(
                              key: _cardKeys[meeting.meetingKey],
                              child: _buildRaceCard(
                                meeting: meeting,
                                roundNum: index + 1,
                                isNext: isNext,
                                isDone: isDone,
                                isExpanded: _expandedKeys.contains(meeting.meetingKey),
                                sessions: sessions,
                                timezone: timezone,
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRaceCard({
    required MeetingModel meeting,
    required int roundNum,
    required bool isNext,
    required bool isDone,
    required bool isExpanded,
    required List<SessionModel> sessions,
    required AppTimezone timezone,
  }) {
    String dateRange = 'TBD';
    if (meeting.dateStart != null && meeting.dateEnd != null) {
      dateRange =
          '${formatDateTimeInZone(meeting.dateStart!, timezone, 'MMM dd')} – ${formatDateTimeInZone(meeting.dateEnd!, timezone, 'dd')}';
    } else if (meeting.dateStart != null) {
      dateRange = formatDateTimeInZone(meeting.dateStart!, timezone, 'MMM dd');
    }

    final borderColor = isNext
        ? AppColors.f1Red
        : isExpanded
            ? AppColors.racingGold
            : const Color(0xFF3E3D44);

    final tzLabel =
        timezone == AppTimezone.local ? 'LOCAL' : timezone.name.toUpperCase();

    final circuitSeed =
        '${meeting.circuitShortName} ${meeting.location} ${meeting.meetingName} ${meeting.countryName}';

    return Container(
      decoration: BoxDecoration(
        color: isNext ? const Color(0xFF1A1415) : const Color(0xFF17171B),
        border: Border.all(
          color: borderColor,
          width: isNext || isExpanded ? 2 : 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => _toggleMeeting(meeting.meetingKey),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top telemetry bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isNext
                        ? AppColors.f1Red.withValues(alpha: 0.22)
                        : const Color(0xFF232329),
                    border: const Border(
                      bottom: BorderSide(color: Color(0xFF35343B), width: 1),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            color: isNext ? AppColors.f1Red : Colors.black,
                            child: Text(
                              'ROUND ${pad2(roundNum)}',
                              style: AppTypography.monoSmall.copyWith(
                                color: Colors.white,
                                fontSize: 10,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (isNext)
                            const StitchBadge(
                              label: 'NEXT GP',
                              borderColor: AppColors.f1Red,
                              dotColor: AppColors.f1Red,
                              textColor: Colors.white,
                            )
                          else if (isDone)
                            const StitchBadge(
                              label: 'FINISHED',
                              borderColor: Color(0xFF5A5960),
                              textColor: Color(0xFFD6D4CF),
                            )
                          else
                            const StitchBadge(
                              label: 'UPCOMING',
                              borderColor: Color(0xFF4A4952),
                              textColor: Color(0xFFE8E6E1),
                            ),
                        ],
                      ),
                      Text(
                        '${countryFlagEmoji(meeting.countryCode)} ${dateRange.toUpperCase()}',
                        style: AppTypography.monoSmall.copyWith(
                          color: AppColors.racingGold,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),

                // Race title + high-contrast location + TAPPABLE FULLSCREEN circuit map
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 12, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              meeting.meetingName.toUpperCase(),
                              style: AppTypography.headlineSmall.copyWith(
                                fontSize: 25,
                                color: Colors.white,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              meeting.circuitShortName.isNotEmpty
                                  ? meeting.circuitShortName.toUpperCase()
                                  : meeting.countryName.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.titleSmall.copyWith(
                                fontSize: 11.5,
                                color: const Color(0xFFE0DDD6),
                                letterSpacing: 0.4,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${meeting.location}, ${meeting.countryName}'.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.monoSmall.copyWith(
                                fontSize: 9.5,
                                color: const Color(0xFFAFAEB5),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Tappable real F1 circuit map → opens high-res zoomable viewer!
                      GestureDetector(
                        onTap: () {
                          CircuitMapViewerScreen.open(
                            context,
                            seed: circuitSeed,
                            title: meeting.meetingName,
                            subtitle: meeting.circuitShortName.isNotEmpty
                                ? '${meeting.circuitShortName} • ${meeting.location}, ${meeting.countryName}'
                                : '${meeting.location}, ${meeting.countryName}',
                            badgeLabel: 'ROUND ${pad2(roundNum)}',
                            dateLabel: dateRange,
                            countryCode: meeting.countryCode,
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0B0B0D),
                            border: Border.all(
                              color: isNext
                                  ? AppColors.f1Red.withValues(alpha: 0.75)
                                  : const Color(0xFF42414A),
                              width: 1,
                            ),
                          ),
                          child: Stack(
                            children: [
                              CircuitVectorMark(
                                seed: circuitSeed,
                                width: 96,
                                height: 62,
                                strokeColor: Colors.white,
                              ),
                              const Positioned(
                                right: 0,
                                bottom: 0,
                                child: Icon(
                                  Icons.open_in_full,
                                  size: 11.5,
                                  color: AppColors.racingGold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Unmistakable expandable trigger footer bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: isExpanded
                        ? AppColors.racingGold.withValues(alpha: 0.14)
                        : const Color(0xFF1E1E24),
                    border: const Border(
                      top: BorderSide(color: Color(0xFF313038), width: 1),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.schedule,
                            size: 14,
                            color: isExpanded
                                ? AppColors.racingGold
                                : const Color(0xFFD8D6D1),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isExpanded
                                ? 'HIDE WEEKEND SCHEDULE'
                                : 'VIEW WEEKEND SCHEDULE (${sessions.isEmpty ? 0 : sessions.length} SESSIONS)',
                            style: AppTypography.monoSmall.copyWith(
                              color: isExpanded ? AppColors.racingGold : Colors.white,
                              fontSize: 10,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: isExpanded ? AppColors.racingGold : Colors.white,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Expanded full weekend schedule
          if (isExpanded)
            Container(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
              decoration: const BoxDecoration(
                color: Color(0xFF0D0D10),
                border: Border(
                  top: BorderSide(color: Color(0xFF313038), width: 1),
                ),
              ),
              child: sessions.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'SESSION TIMES WILL BE PUBLISHED SOON',
                        style: AppTypography.monoSmall.copyWith(
                          color: const Color(0xFFD0CEC9),
                          fontSize: 10,
                        ),
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'FULL WEEKEND TIMETABLE',
                              style: AppTypography.labelSmall.copyWith(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                            ),
                            Text(
                              'TIME ($tzLabel)',
                              style: AppTypography.monoSmall.copyWith(
                                color: AppColors.racingGold,
                                fontSize: 9.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...sessions.map((s) {
                          final isRace = s.sessionName.toLowerCase() == 'race';
                          final isQuali =
                              s.sessionName.toLowerCase().contains('qualifying');
                          final timeStr = s.dateStart != null
                              ? formatDateTimeInZone(
                                      s.dateStart!, timezone, 'EEE dd MMM • HH:mm')
                                  .toUpperCase()
                              : 'TBD';
                          return Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isRace
                                  ? AppColors.f1Red.withValues(alpha: 0.14)
                                  : const Color(0xFF17171B),
                              border: Border.all(
                                color: isRace
                                    ? AppColors.f1Red
                                    : const Color(0xFF33323A),
                                width: isRace ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  s.sessionName.toUpperCase(),
                                  style: AppTypography.titleSmall.copyWith(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  timeStr,
                                  style: AppTypography.monoSmall.copyWith(
                                    color: (isRace || isQuali)
                                        ? AppColors.racingGold
                                        : const Color(0xFFE4E2DD),
                                    fontSize: 10.5,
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
      ),
    );
  }
}
