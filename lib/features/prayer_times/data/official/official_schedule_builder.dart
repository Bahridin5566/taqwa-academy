import 'package:taqwa_academy/features/prayer_times/data/official/official_month_calendar.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/prayer_interval_schedule_builder.dart';
import 'package:taqwa_academy/features/prayer_times/domain/daily_prayer_schedule.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_schedule_source.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_time_adjustments.dart';

class OfficialScheduleBuilder {
  const OfficialScheduleBuilder({
    PrayerIntervalScheduleBuilder? intervalBuilder,
  }) : _intervalBuilder =
           intervalBuilder ?? const PrayerIntervalScheduleBuilder();

  final PrayerIntervalScheduleBuilder _intervalBuilder;

  List<DailyPrayerSchedule> buildRange({
    required OfficialMonthCalendar calendar,
    required DateTime startDate,
    required int dayCount,
    required int offsetMinutes,
    required String timezoneId,
    PrayerTimeAdjustments adjustments = const PrayerTimeAdjustments(),
    PrayerScheduleSource source = PrayerScheduleSource.officialCache,
  }) {
    final schedules = <DailyPrayerSchedule>[];
    for (var i = 0; i < dayCount; i++) {
      final date = DateTime(startDate.year, startDate.month, startDate.day + i);
      final key =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final day = calendar.days[key];
      if (day == null) continue;
      schedules.add(
        _buildDay(
          date: date,
          day: day,
          offsetMinutes: offsetMinutes,
          timezoneId: timezoneId,
          adjustments: adjustments,
          source: source,
        ),
      );
    }
    return schedules;
  }

  DailyPrayerSchedule? buildDay({
    required OfficialMonthCalendar calendar,
    required DateTime date,
    required int offsetMinutes,
    required String timezoneId,
    PrayerTimeAdjustments adjustments = const PrayerTimeAdjustments(),
    PrayerScheduleSource source = PrayerScheduleSource.officialCache,
  }) {
    final key =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final day = calendar.days[key];
    if (day == null) return null;
    if (calendar.yearMonth !=
        '${date.year}-${date.month.toString().padLeft(2, '0')}') {
      return null;
    }
    return _buildDay(
      date: date,
      day: day,
      offsetMinutes: offsetMinutes,
      timezoneId: timezoneId,
      adjustments: adjustments,
      source: source,
    );
  }

  DailyPrayerSchedule _buildDay({
    required DateTime date,
    required Map<String, String> day,
    required int offsetMinutes,
    required String timezoneId,
    required PrayerTimeAdjustments adjustments,
    required PrayerScheduleSource source,
  }) {
    return _intervalBuilder.buildFromOfficialStorage(
      date: date,
      dayStorage: day,
      offsetMinutes: offsetMinutes,
      timezoneId: timezoneId,
      source: source,
      adjustments: adjustments,
    );
  }
}
