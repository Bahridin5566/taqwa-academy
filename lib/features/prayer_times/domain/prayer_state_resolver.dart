import 'package:taqwa_academy/features/prayer_times/domain/current_prayer_state.dart';
import 'package:taqwa_academy/features/prayer_times/domain/daily_prayer_schedule.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';

/// Resolves current/next prayer state including post-sunrise and midnight edges.
class PrayerStateResolver {
  const PrayerStateResolver();

  CurrentPrayerState resolve({
    required DailyPrayerSchedule today,
    required DailyPrayerSchedule tomorrow,
    required DateTime now,
  }) {
    final fajr = today.timeFor(PrayerName.fajr);
    final sunrise = today.timeFor(PrayerName.sunrise);
    final dhuhr = today.timeFor(PrayerName.dhuhr);
    final asr = today.timeFor(PrayerName.asr);
    final maghrib = today.timeFor(PrayerName.maghrib);
    final isha = today.timeFor(PrayerName.isha);
    final nextFajr = tomorrow.timeFor(PrayerName.fajr);

    if (now.isBefore(fajr)) {
      return CurrentPrayerState(
        mode: PrayerCardMode.waitingForNext,
        nextPrayer: PrayerName.fajr,
        nextPrayerTime: fajr,
      );
    }

    if (now.isBefore(sunrise)) {
      return CurrentPrayerState(
        mode: PrayerCardMode.waitingForNext,
        nextPrayer: PrayerName.dhuhr,
        nextPrayerTime: dhuhr,
      );
    }

    if (now.isBefore(dhuhr)) {
      return CurrentPrayerState(
        mode: PrayerCardMode.waitingForNext,
        nextPrayer: PrayerName.dhuhr,
        nextPrayerTime: dhuhr,
      );
    }

    if (now.isBefore(asr)) {
      return CurrentPrayerState(
        mode: PrayerCardMode.inPrayerPeriod,
        currentPrayer: PrayerName.dhuhr,
        currentPrayerStart: dhuhr,
        nextPrayer: PrayerName.asr,
        nextPrayerTime: asr,
        followingPrayer: PrayerName.asr,
        followingPrayerTime: asr,
      );
    }

    if (now.isBefore(maghrib)) {
      return CurrentPrayerState(
        mode: PrayerCardMode.inPrayerPeriod,
        currentPrayer: PrayerName.asr,
        currentPrayerStart: asr,
        nextPrayer: PrayerName.maghrib,
        nextPrayerTime: maghrib,
        followingPrayer: PrayerName.maghrib,
        followingPrayerTime: maghrib,
      );
    }

    if (now.isBefore(isha)) {
      return CurrentPrayerState(
        mode: PrayerCardMode.inPrayerPeriod,
        currentPrayer: PrayerName.maghrib,
        currentPrayerStart: maghrib,
        nextPrayer: PrayerName.isha,
        nextPrayerTime: isha,
        followingPrayer: PrayerName.isha,
        followingPrayerTime: isha,
      );
    }

    if (now.isBefore(nextFajr)) {
      return CurrentPrayerState(
        mode: PrayerCardMode.inPrayerPeriod,
        currentPrayer: PrayerName.isha,
        currentPrayerStart: isha,
        nextPrayer: PrayerName.fajr,
        nextPrayerTime: nextFajr,
        followingPrayer: PrayerName.fajr,
        followingPrayerTime: nextFajr,
      );
    }

    return CurrentPrayerState(
      mode: PrayerCardMode.waitingForNext,
      nextPrayer: PrayerName.fajr,
      nextPrayerTime: nextFajr,
    );
  }
}
