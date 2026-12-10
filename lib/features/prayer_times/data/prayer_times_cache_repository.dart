import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/features/prayer_times/domain/daily_prayer_schedule.dart';

class PrayerTimesCacheRepository {
  PrayerTimesCacheRepository(this._prefs);

  static const _key = 'prayer_times_cache_v2';

  final SharedPreferences _prefs;

  List<DailyPrayerSchedule>? get cachedSchedules {
    final raw = _prefs.getString(_key);
    if (raw == null) return null;
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => DailyPrayerSchedule.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(List<DailyPrayerSchedule> schedules) async {
    final encoded = jsonEncode(schedules.map((s) => s.toJson()).toList());
    await _prefs.setString(_key, encoded);
  }

  Future<void> clear() async {
    await _prefs.remove(_key);
  }

  DailyPrayerSchedule? scheduleForDate(DateTime date) {
    final schedules = cachedSchedules;
    if (schedules == null) return null;
    for (final schedule in schedules) {
      if (_sameDay(schedule.date, date)) return schedule;
    }
    return null;
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
