import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';
import 'package:taqwa_academy/features/prayer_times/domain/scheduled_prayer_notification.dart';

/// Why a prayer notification was not scheduled.
enum PrayerNotificationSkipReason {
  masterDisabled('master_disabled'),
  prayerDisabled('prayer_disabled'),
  missingEntry('missing_entry'),
  notInFuture('not_in_future'),
  beyondWindow('beyond_window'),
  noPermission('no_permission');

  const PrayerNotificationSkipReason(this.code);

  final String code;
}

/// Outcome of planning a single prayer notification.
class PrayerNotificationPlanOutcome {
  const PrayerNotificationPlanOutcome({
    required this.dateKey,
    required this.prayer,
    this.planned,
    this.skipReason,
    this.expectedLocalTime,
    this.expectedUtcIso,
    this.scheduledUtcIso,
    this.isAfterNow,
  });

  final String dateKey;
  final PrayerName prayer;
  final ScheduledPrayerNotification? planned;
  final PrayerNotificationSkipReason? skipReason;
  final String? expectedLocalTime;
  final String? expectedUtcIso;
  final String? scheduledUtcIso;
  final bool? isAfterNow;

  bool get wasCreated => planned != null;
}

/// Pending notification row mapped for the debug screen.
class PendingNotificationRow {
  const PendingNotificationRow({
    required this.notificationId,
    required this.title,
    required this.body,
    this.payload,
    this.foundInPlanned,
  });

  final int notificationId;
  final String? title;
  final String? body;
  final String? payload;
  final ScheduledPrayerNotification? foundInPlanned;
}

/// Asr-today diagnostic block shown on the debug screen.
class AsrTodayDiagnostic {
  const AsrTodayDiagnostic({
    required this.dateKey,
    required this.expectedLocalTime,
    required this.expectedUtcIso,
    required this.notificationId,
    required this.foundInPending,
    required this.foundInPlanned,
    this.skipReason,
    this.scheduleTimezoneId,
    this.deviceTimezoneId,
    this.locationTimezoneId,
    this.isAfterNow,
    this.displayedLocalTime,
    this.scheduledLocalTime,
    this.nowLocalTime,
  });

  final String dateKey;
  final String expectedLocalTime;
  final String expectedUtcIso;
  final int notificationId;
  final bool foundInPending;
  final bool foundInPlanned;
  final PrayerNotificationSkipReason? skipReason;
  final String? scheduleTimezoneId;
  final String? deviceTimezoneId;
  final String? locationTimezoneId;
  final bool? isAfterNow;
  final String? displayedLocalTime;
  final String? scheduledLocalTime;
  final String? nowLocalTime;
}

/// Channel metadata for debug display.
class PrayerNotificationChannelInfo {
  const PrayerNotificationChannelInfo({
    required this.channelId,
    required this.channelName,
    required this.importance,
    required this.soundEnabled,
    required this.vibrationEnabled,
  });

  final String channelId;
  final String channelName;
  final String importance;
  final bool soundEnabled;
  final bool vibrationEnabled;
}

/// Full snapshot after reschedule or debug refresh.
class PrayerNotificationDiagnostics {
  const PrayerNotificationDiagnostics({
    required this.planned,
    required this.outcomes,
    required this.pending,
    required this.asrToday,
    required this.channel,
    required this.deviceTimezoneId,
    required this.locationTimezoneId,
    required this.rescheduleCompletedAtUtc,
    this.lastRescheduleError,
  });

  final List<ScheduledPrayerNotification> planned;
  final List<PrayerNotificationPlanOutcome> outcomes;
  final List<PendingNotificationRow> pending;
  final AsrTodayDiagnostic? asrToday;
  final PrayerNotificationChannelInfo channel;
  final String deviceTimezoneId;
  final String locationTimezoneId;
  final DateTime rescheduleCompletedAtUtc;
  final String? lastRescheduleError;
}
