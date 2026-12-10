import 'package:timezone/timezone.dart' as tz;

/// Testable clock for prayer-time logic. All comparisons use absolute UTC instants.
class PrayerClock {
  const PrayerClock({DateTime? fixedNowUtc}) : _fixedNowUtc = fixedNowUtc;

  final DateTime? _fixedNowUtc;

  /// Current moment as UTC instant (`isUtc: true`).
  DateTime get nowUtc => _fixedNowUtc ?? DateTime.now().toUtc();

  /// Current moment in the selected location timezone.
  tz.TZDateTime nowInLocation(String timezoneId) {
    final location = tz.getLocation(timezoneId);
    return tz.TZDateTime.fromMillisecondsSinceEpoch(
      location,
      nowUtc.millisecondsSinceEpoch,
    );
  }

  /// Calendar date (y/m/d) in the location timezone.
  DateTime calendarDateInLocation(String timezoneId) {
    final local = nowInLocation(timezoneId);
    return DateTime(local.year, local.month, local.day);
  }

  /// Converts adhan_dart output (UTC-initialized DateTime) to absolute instant.
  /// See adhan_dart README: use [tz.TZDateTime.from], not component rebuild.
  static DateTime instantFromAdhanUtc(DateTime adhanUtc, String timezoneId) {
    final location = tz.getLocation(timezoneId);
    final local = tz.TZDateTime.from(adhanUtc.toUtc(), location);
    return DateTime.fromMillisecondsSinceEpoch(
      local.millisecondsSinceEpoch,
      isUtc: true,
    );
  }

  /// Formats an absolute instant for display in the location timezone (24h HH:mm).
  static String formatTimeHm(DateTime instantUtc, String timezoneId) {
    final location = tz.getLocation(timezoneId);
    final local = tz.TZDateTime.from(instantUtc.toUtc(), location);
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static Duration durationUntil(DateTime fromUtc, DateTime toUtc) {
    final diff =
        toUtc.toUtc().millisecondsSinceEpoch -
        fromUtc.toUtc().millisecondsSinceEpoch;
    if (diff <= 0) return Duration.zero;
    return Duration(milliseconds: diff);
  }
}
