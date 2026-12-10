import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';

/// Debug/diagnostic record for a planned prayer notification.
class ScheduledPrayerNotification {
  const ScheduledPrayerNotification({
    required this.notificationId,
    required this.dateKey,
    required this.prayer,
    required this.scheduledLocalIso,
    required this.finalInstantUtc,
    this.officialInstantUtc,
    required this.userAdjustmentMinutes,
    required this.regionalOffsetMinutes,
    required this.source,
    required this.timezoneId,
    this.offsetMinutesBefore = 0,
  });

  final int notificationId;
  final String dateKey;
  final PrayerName prayer;
  final String scheduledLocalIso;
  final DateTime finalInstantUtc;
  final DateTime? officialInstantUtc;
  final int userAdjustmentMinutes;
  final int regionalOffsetMinutes;
  final String source;
  final String timezoneId;
  final int offsetMinutesBefore;
}
