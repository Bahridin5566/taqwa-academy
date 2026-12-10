import 'package:taqwa_academy/features/prayer_times/domain/prayer_clock.dart';

export 'package:taqwa_academy/features/prayer_times/domain/prayer_clock.dart'
    show PrayerClock;

String formatTimeHm(DateTime instantUtc, String timezoneId) =>
    PrayerClock.formatTimeHm(instantUtc, timezoneId);

Duration durationUntil(DateTime fromUtc, DateTime toUtc) =>
    PrayerClock.durationUntil(fromUtc, toUtc);
