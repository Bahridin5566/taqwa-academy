import 'package:timezone/timezone.dart' as tz;
import 'package:taqwa_academy/features/prayer_times/domain/daily_prayer_schedule.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_notification_diagnostics.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_notification_id.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_notification_settings.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_schedule_metadata.dart';
import 'package:taqwa_academy/features/prayer_times/domain/scheduled_prayer_notification.dart';

class PrayerNotificationPlanner {
  const PrayerNotificationPlanner();

  List<ScheduledPrayerNotification> plan({
    required List<DailyPrayerSchedule> schedules,
    required PrayerNotificationSettings settings,
    required String timezoneId,
    required tz.TZDateTime nowLocal,
    required int daysAhead,
    PrayerScheduleMetadata? metadata,
    DateTime? nowUtc,
  }) {
    return planDetailed(
      schedules: schedules,
      settings: settings,
      timezoneId: timezoneId,
      nowLocal: nowLocal,
      daysAhead: daysAhead,
      metadata: metadata,
      nowUtc: nowUtc,
    ).where((o) => o.planned != null).map((o) => o.planned!).toList();
  }

  List<PrayerNotificationPlanOutcome> planDetailed({
    required List<DailyPrayerSchedule> schedules,
    required PrayerNotificationSettings settings,
    required String timezoneId,
    required tz.TZDateTime nowLocal,
    required int daysAhead,
    PrayerScheduleMetadata? metadata,
    DateTime? nowUtc,
  }) {
    if (!settings.masterEnabled) return const [];

    final location = tz.getLocation(timezoneId);
    final effectiveNowUtc = (nowUtc ?? nowLocal.toUtc()).toUtc();
    final limitUtc = effectiveNowUtc.add(Duration(days: daysAhead));
    final source = metadata?.source.name ?? 'unknown';
    final regionalOffset = metadata?.offsetMinutes ?? 0;
    final outcomes = <PrayerNotificationPlanOutcome>[];

    for (final schedule in schedules) {
      final date = DateTime(
        schedule.date.year,
        schedule.date.month,
        schedule.date.day,
      );
      for (final prayer in PrayerName.worshipPrayers) {
        final pref = settings.forPrayer(prayer);
        if (!pref.enabled) {
          outcomes.add(
            PrayerNotificationPlanOutcome(
              dateKey: PrayerNotificationIds.dateKey(date),
              prayer: prayer,
              skipReason: PrayerNotificationSkipReason.prayerDisabled,
            ),
          );
          continue;
        }

        final entry = schedule.entryFor(prayer);
        if (entry == null) {
          outcomes.add(
            PrayerNotificationPlanOutcome(
              dateKey: PrayerNotificationIds.dateKey(date),
              prayer: prayer,
              skipReason: PrayerNotificationSkipReason.missingEntry,
            ),
          );
          continue;
        }

        final scheduled = tz.TZDateTime.fromMillisecondsSinceEpoch(
          location,
          entry.instantUtc.toUtc().millisecondsSinceEpoch,
        ).subtract(Duration(minutes: pref.offset.minutesBefore));
        final scheduledUtc = scheduled.toUtc();
        final isAfterNow = scheduledUtc.isAfter(effectiveNowUtc);

        if (!isAfterNow) {
          outcomes.add(
            PrayerNotificationPlanOutcome(
              dateKey: PrayerNotificationIds.dateKey(date),
              prayer: prayer,
              skipReason: PrayerNotificationSkipReason.notInFuture,
              expectedLocalTime: _hm(scheduled),
              expectedUtcIso: entry.instantUtc.toUtc().toIso8601String(),
              scheduledUtcIso: scheduledUtc.toIso8601String(),
              isAfterNow: false,
            ),
          );
          continue;
        }

        if (scheduledUtc.isAfter(limitUtc)) {
          outcomes.add(
            PrayerNotificationPlanOutcome(
              dateKey: PrayerNotificationIds.dateKey(date),
              prayer: prayer,
              skipReason: PrayerNotificationSkipReason.beyondWindow,
              expectedLocalTime: _hm(scheduled),
              expectedUtcIso: entry.instantUtc.toUtc().toIso8601String(),
              scheduledUtcIso: scheduledUtc.toIso8601String(),
              isAfterNow: true,
            ),
          );
          continue;
        }

        outcomes.add(
          PrayerNotificationPlanOutcome(
            dateKey: PrayerNotificationIds.dateKey(date),
            prayer: prayer,
            planned: ScheduledPrayerNotification(
              notificationId: PrayerNotificationIds.forDateAndPrayer(
                date,
                prayer,
              ),
              dateKey: PrayerNotificationIds.dateKey(date),
              prayer: prayer,
              scheduledLocalIso: scheduled.toIso8601String(),
              finalInstantUtc: entry.instantUtc,
              officialInstantUtc: entry.officialInstantUtc,
              userAdjustmentMinutes: entry.adjustmentMinutes,
              regionalOffsetMinutes: regionalOffset,
              source: source,
              timezoneId: timezoneId,
              offsetMinutesBefore: pref.offset.minutesBefore,
            ),
            expectedLocalTime: _hm(scheduled),
            expectedUtcIso: entry.instantUtc.toUtc().toIso8601String(),
            scheduledUtcIso: scheduledUtc.toIso8601String(),
            isAfterNow: true,
          ),
        );
      }
    }

    return outcomes;
  }

  /// Calendar-day IDs to cancel before scheduling. Includes one extra day so
  /// rolling-window edge cases are covered.
  Iterable<int> idsForRange({
    required DateTime startDate,
    required int dayCount,
  }) sync* {
    final normalized = DateTime(startDate.year, startDate.month, startDate.day);
    for (var i = 0; i <= dayCount; i++) {
      final date = DateTime(
        normalized.year,
        normalized.month,
        normalized.day + i,
      );
      for (final prayer in PrayerName.worshipPrayers) {
        yield PrayerNotificationIds.forDateAndPrayer(date, prayer);
      }
    }
  }

  static String _hm(tz.TZDateTime value) {
    final h = value.hour.toString().padLeft(2, '0');
    final m = value.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
