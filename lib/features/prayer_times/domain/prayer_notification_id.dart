import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';

/// Deterministic notification IDs derived from calendar date + prayer name.
abstract final class PrayerNotificationIds {
  static const minPrayerId = 10000;
  static const maxPrayerId = 59999;

  static int forDateAndPrayer(DateTime date, PrayerName prayer) {
    final worshipIndex = switch (prayer) {
      PrayerName.fajr => 0,
      PrayerName.dhuhr => 1,
      PrayerName.asr => 2,
      PrayerName.maghrib => 3,
      PrayerName.isha => 4,
      PrayerName.sunrise => throw ArgumentError('Sunrise is not notifiable'),
    };
    final y = date.year - 2000;
    final dayOfYear = (date.month - 1) * 31 + (date.day - 1);
    final encoded = y * 372 + dayOfYear;
    return minPrayerId + encoded * 5 + worshipIndex;
  }

  static String dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
