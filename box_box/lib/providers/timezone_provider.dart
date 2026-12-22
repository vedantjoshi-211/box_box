import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppTimezone {
  local('Local', null),
  ist('IST', 'Asia/Kolkata'),
  et('ET', 'America/New_York'),
  gmt('GMT', 'UTC'),
  cet('CET', 'Europe/Paris');

  final String displayName;
  final String? tzName;

  const AppTimezone(this.displayName, this.tzName);

  /// Convert to string for storage
  String get storageKey => name;

  /// Create from storage string
  static AppTimezone fromStorage(String value) {
    return AppTimezone.values.firstWhere(
      (tz) => tz.name == value,
      orElse: () => AppTimezone.ist,
    );
  }
}

class TimezoneNotifier extends Notifier<AppTimezone> {
  static const _prefsKey = 'user_timezone';

  @override
  AppTimezone build() {
    // Load persisted timezone synchronously during build
    // We use a default and then update asynchronously
    _loadTimezone();
    return AppTimezone.ist;
  }

  Future<void> _loadTimezone() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString(_prefsKey);
      if (stored != null) {
        state = AppTimezone.fromStorage(stored);
      }
    } catch (e) {
      print('⚠️ Failed to load timezone preference: $e');
    }
  }

  Future<void> setTimezone(AppTimezone timezone) async {
    state = timezone;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, timezone.storageKey);
    } catch (e) {
      print('⚠️ Failed to save timezone preference: $e');
    }
  }
}

final timezoneProvider = NotifierProvider<TimezoneNotifier, AppTimezone>(() {
  return TimezoneNotifier();
});
