import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Selected primary tab index in [HomeScreen]:
///   0 = Home
///   1 = Calendar
///   2 = Standings
///   3 = Results (Race Weekend Hub)
///   4 = Paddock Club
class SelectedTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setTab(int index) {
    state = index;
  }
}

final selectedTabProvider = NotifierProvider<SelectedTabNotifier, int>(
  SelectedTabNotifier.new,
);

/// Selected sub-tab inside [StandingsScreen]:
///   0 = Drivers
///   1 = Constructors
class StandingsTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setTab(int index) {
    state = index;
  }
}

final standingsTabProvider = NotifierProvider<StandingsTabNotifier, int>(
  StandingsTabNotifier.new,
);

/// Meeting key that Calendar should auto-expand & scroll to when opened from Home.
class CalendarFocusMeetingNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void focus(int? meetingKey) {
    state = meetingKey;
  }
}

final calendarFocusMeetingProvider =
    NotifierProvider<CalendarFocusMeetingNotifier, int?>(
  CalendarFocusMeetingNotifier.new,
);
