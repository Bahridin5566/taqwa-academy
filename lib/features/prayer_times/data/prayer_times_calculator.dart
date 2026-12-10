import 'package:adhan_dart/adhan_dart.dart' as adhan;
import 'package:timezone/timezone.dart' as tz;
import 'package:taqwa_academy/features/prayer_times/data/official/prayer_interval_schedule_builder.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_clock.dart';
import 'package:taqwa_academy/features/prayer_times/domain/daily_prayer_schedule.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_location.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_time_adjustments.dart';

class PrayerTimesCalculator {
  const PrayerTimesCalculator({PrayerIntervalScheduleBuilder? intervalBuilder})
    : _intervalBuilder =
          intervalBuilder ?? const PrayerIntervalScheduleBuilder();

  final PrayerIntervalScheduleBuilder _intervalBuilder;

  List<DailyPrayerSchedule> calculateRange({
    required PrayerLocation location,
    required PrayerCalculationSettings settings,
    required PrayerTimeAdjustments adjustments,
    required DateTime startDate,
    required int dayCount,
  }) {
    final coordinates = adhan.Coordinates(
      location.latitude,
      location.longitude,
    );
    final params = _buildParameters(settings, adjustments, coordinates);

    final schedules = <DailyPrayerSchedule>[];
    for (var i = 0; i < dayCount; i++) {
      final date = DateTime(startDate.year, startDate.month, startDate.day + i);
      schedules.add(
        _calculateDay(
          date: date,
          coordinates: coordinates,
          params: params,
          timezoneId: location.timezoneId,
          adjustments: adjustments,
          nextDayFajrStartUtc: _nextDayFajrStart(
            date: date.add(const Duration(days: 1)),
            coordinates: coordinates,
            params: params,
            timezoneId: location.timezoneId,
          ),
        ),
      );
    }
    return schedules;
  }

  DailyPrayerSchedule calculateDay({
    required PrayerLocation location,
    required PrayerCalculationSettings settings,
    required PrayerTimeAdjustments adjustments,
    required DateTime date,
  }) {
    final coordinates = adhan.Coordinates(
      location.latitude,
      location.longitude,
    );
    final params = _buildParameters(settings, adjustments, coordinates);
    final day = DateTime(date.year, date.month, date.day);
    return _calculateDay(
      date: day,
      coordinates: coordinates,
      params: params,
      timezoneId: location.timezoneId,
      adjustments: adjustments,
      nextDayFajrStartUtc: _nextDayFajrStart(
        date: day.add(const Duration(days: 1)),
        coordinates: coordinates,
        params: params,
        timezoneId: location.timezoneId,
      ),
    );
  }

  adhan.CalculationParameters _buildParameters(
    PrayerCalculationSettings settings,
    PrayerTimeAdjustments adjustments,
    adhan.Coordinates coordinates,
  ) {
    final params = _methodParameters(settings.methodId);
    params.madhab =
        settings.hanafiAsr ? adhan.Madhab.hanafi : adhan.Madhab.shafi;
    params.rounding = adhan.Rounding.nearest;
    params.highLatitudeRule = adhan.HighLatitudeRule.recommended(coordinates);
    params.adjustments = {
      adhan.Prayer.fajr: 0,
      adhan.Prayer.sunrise: 0,
      adhan.Prayer.dhuhr: 0,
      adhan.Prayer.asr: 0,
      adhan.Prayer.maghrib: 0,
      adhan.Prayer.isha: 0,
    };
    return params;
  }

  adhan.CalculationParameters _methodParameters(String methodId) {
    return switch (methodId) {
      PrayerCalculationSettings.egyptian =>
        adhan.CalculationMethodParameters.egyptian(),
      PrayerCalculationSettings.karachi =>
        adhan.CalculationMethodParameters.karachi(),
      PrayerCalculationSettings.ummAlQura =>
        adhan.CalculationMethodParameters.ummAlQura(),
      PrayerCalculationSettings.northAmerica =>
        adhan.CalculationMethodParameters.northAmerica(),
      PrayerCalculationSettings.dubai =>
        adhan.CalculationMethodParameters.dubai(),
      PrayerCalculationSettings.kuwait =>
        adhan.CalculationMethodParameters.kuwait(),
      PrayerCalculationSettings.qatar =>
        adhan.CalculationMethodParameters.qatar(),
      PrayerCalculationSettings.tehran =>
        adhan.CalculationMethodParameters.tehran(),
      PrayerCalculationSettings.singapore =>
        adhan.CalculationMethodParameters.singapore(),
      PrayerCalculationSettings.turkiye =>
        adhan.CalculationMethodParameters.turkiye(),
      _ => adhan.CalculationMethodParameters.muslimWorldLeague(),
    };
  }

  DailyPrayerSchedule _calculateDay({
    required DateTime date,
    required adhan.Coordinates coordinates,
    required adhan.CalculationParameters params,
    required String timezoneId,
    required PrayerTimeAdjustments adjustments,
    required DateTime nextDayFajrStartUtc,
  }) {
    final location = tz.getLocation(timezoneId);
    final calcDate = tz.TZDateTime(location, date.year, date.month, date.day);
    final times = adhan.PrayerTimes(
      date: calcDate,
      coordinates: coordinates,
      calculationParameters: params,
      precision: false,
    );

    final worshipStarts = <PrayerName, DateTime>{
      PrayerName.fajr: PrayerClock.instantFromAdhanUtc(times.fajr, timezoneId),
      PrayerName.sunrise: PrayerClock.instantFromAdhanUtc(
        times.sunrise,
        timezoneId,
      ),
      PrayerName.dhuhr: PrayerClock.instantFromAdhanUtc(
        times.dhuhr,
        timezoneId,
      ),
      PrayerName.asr: PrayerClock.instantFromAdhanUtc(times.asr, timezoneId),
      PrayerName.maghrib: PrayerClock.instantFromAdhanUtc(
        times.maghrib,
        timezoneId,
      ),
      PrayerName.isha: PrayerClock.instantFromAdhanUtc(times.isha, timezoneId),
    };

    return _intervalBuilder.buildFromWorshipInstants(
      date: date,
      worshipStartsUtc: worshipStarts,
      nextDayFajrStartUtc: nextDayFajrStartUtc,
      timezoneId: timezoneId,
      adjustments: adjustments,
    );
  }

  DateTime _nextDayFajrStart({
    required DateTime date,
    required adhan.Coordinates coordinates,
    required adhan.CalculationParameters params,
    required String timezoneId,
  }) {
    final location = tz.getLocation(timezoneId);
    final calcDate = tz.TZDateTime(location, date.year, date.month, date.day);
    final times = adhan.PrayerTimes(
      date: calcDate,
      coordinates: coordinates,
      calculationParameters: params,
      precision: false,
    );
    return PrayerClock.instantFromAdhanUtc(times.fajr, timezoneId);
  }
}
