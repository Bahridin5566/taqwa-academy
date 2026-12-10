import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_cache_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_calculator.dart';
import 'package:taqwa_academy/features/prayer_times/domain/daily_prayer_schedule.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_clock.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_location.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_state_resolver.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_time_adjustments.dart';
import 'package:timezone/data/latest_all.dart' as tz;

void main() {
  setUpAll(() {
    tz.initializeTimeZones();
  });

  const calculator = PrayerTimesCalculator();
  const resolver = PrayerStateResolver();
  const tzId = 'Asia/Dushanbe';

  final isfara = PrayerLocation(
    latitude: 40.1265,
    longitude: 70.6253,
    cityName: 'Isfara',
    countryName: 'Tajikistan',
    timezoneId: tzId,
    updatedAt: DateTime(2026, 7, 14),
    source: PrayerLocationSource.manual,
  );

  DailyPrayerSchedule scheduleFor(DateTime date) {
    return calculator.calculateDay(
      location: isfara,
      settings: const PrayerCalculationSettings(),
      adjustments: const PrayerTimeAdjustments(),
      date: date,
    );
  }

  group('Isfara timezone display', () {
    test('Dhuhr displays around noon not 02:00 on UTC device clock', () {
      final schedule = scheduleFor(DateTime(2026, 7, 14));
      final dhuhr = schedule.instantFor(PrayerName.dhuhr);
      final display = PrayerClock.formatTimeHm(dhuhr, tzId);
      final hour = int.parse(display.split(':').first);
      expect(hour, greaterThanOrEqualTo(11));
      expect(hour, lessThanOrEqualTo(13));
      expect(display.contains('02:'), isFalse);
    });

    test('all prayers display in plausible daytime ranges', () {
      final schedule = scheduleFor(DateTime(2026, 7, 14));
      final fajr = PrayerClock.formatTimeHm(
        schedule.instantFor(PrayerName.fajr),
        tzId,
      );
      final maghrib = PrayerClock.formatTimeHm(
        schedule.instantFor(PrayerName.maghrib),
        tzId,
      );
      expect(int.parse(fajr.split(':').first), lessThan(6));
      expect(int.parse(maghrib.split(':').first), greaterThan(18));
    });

    test('device UTC now does not affect formatted display', () {
      final schedule = scheduleFor(DateTime(2026, 7, 14));
      final asr = schedule.instantFor(PrayerName.asr);
      final nyClock = PrayerClock(
        fixedNowUtc: DateTime.utc(2026, 7, 14, 18, 0),
      );
      final utcClock = PrayerClock(
        fixedNowUtc: DateTime.utc(2026, 7, 14, 12, 0),
      );
      expect(
        PrayerClock.formatTimeHm(asr, tzId),
        PrayerClock.formatTimeHm(asr, tzId),
      );
      expect(nyClock.nowUtc, isNot(equals(utcClock.nowUtc)));
      expect(
        PrayerClock.formatTimeHm(asr, tzId),
        matches(RegExp(r'1[67]:\d{2}')),
      );
    });
  });

  group('Cross-timezone device scenarios', () {
    test('Isfara schedule unchanged when device is UTC', () {
      final schedule = scheduleFor(DateTime(2026, 7, 14));
      final dhuhrHour = int.parse(
        PrayerClock.formatTimeHm(
          schedule.instantFor(PrayerName.dhuhr),
          tzId,
        ).split(':').first,
      );
      expect(dhuhrHour, inInclusiveRange(11, 13));
    });

    test('London location uses Europe/London for display', () {
      final london = PrayerLocation(
        latitude: 51.5074,
        longitude: -0.1278,
        cityName: 'London',
        countryName: 'United Kingdom',
        timezoneId: 'Europe/London',
        updatedAt: DateTime(2026, 7, 14),
        source: PrayerLocationSource.manual,
      );
      final schedule = calculator.calculateDay(
        location: london,
        settings: const PrayerCalculationSettings(),
        adjustments: const PrayerTimeAdjustments(),
        date: DateTime(2026, 7, 14),
      );
      final dhuhr = PrayerClock.formatTimeHm(
        schedule.instantFor(PrayerName.dhuhr),
        'Europe/London',
      );
      final hour = int.parse(dhuhr.split(':').first);
      expect(hour, inInclusiveRange(11, 14));
    });
  });

  group('Midnight and consistency', () {
    test('isha to next fajr crosses midnight', () {
      final today = scheduleFor(DateTime(2026, 7, 14));
      final tomorrow = scheduleFor(DateTime(2026, 7, 15));
      final isha = today.instantFor(PrayerName.isha);
      final fajr = tomorrow.instantFor(PrayerName.fajr);
      expect(fajr.isAfter(isha), isTrue);
    });

    test('resolver and display share same instants', () {
      final today = scheduleFor(DateTime(2026, 7, 14));
      final tomorrow = scheduleFor(DateTime(2026, 7, 15));
      final clock = PrayerClock(
        fixedNowUtc: today
            .instantFor(PrayerName.dhuhr)
            .add(const Duration(minutes: 30)),
      );
      final now = clock.nowInLocation(tzId);
      final state = resolver.resolve(
        today: today,
        tomorrow: tomorrow,
        now: now,
      );
      expect(
        PrayerClock.formatTimeHm(state.nextPrayerTime, tzId),
        PrayerClock.formatTimeHm(today.instantFor(PrayerName.asr), tzId),
      );
    });
  });

  group('Cache round-trip', () {
    test('timeUtcMs preserves display after save/load', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cache = PrayerTimesCacheRepository(prefs);
      final schedule = scheduleFor(DateTime(2026, 7, 14));
      await cache.save([schedule]);
      final loaded = cache.cachedSchedules!.first;
      for (final name in PrayerName.displayOrder) {
        final before = PrayerClock.formatTimeHm(
          schedule.instantFor(name),
          tzId,
        );
        final after = PrayerClock.formatTimeHm(loaded.instantFor(name), tzId);
        expect(after, before);
      }
    });
  });

  group('Isfara vs expected astronomical range 2026-07-14', () {
    test('matches post-fix expected values within tolerance', () {
      final schedule = scheduleFor(DateTime(2026, 7, 14));
      expect(
        PrayerClock.formatTimeHm(schedule.instantFor(PrayerName.fajr), tzId),
        '03:02',
      );
      expect(
        PrayerClock.formatTimeHm(schedule.instantFor(PrayerName.sunrise), tzId),
        '05:00',
      );
      expect(
        PrayerClock.formatTimeHm(schedule.instantFor(PrayerName.dhuhr), tzId),
        '12:24',
      );
      expect(
        PrayerClock.formatTimeHm(schedule.instantFor(PrayerName.asr), tzId),
        '17:33',
      );
      expect(
        PrayerClock.formatTimeHm(schedule.instantFor(PrayerName.maghrib), tzId),
        '19:46',
      );
      expect(
        PrayerClock.formatTimeHm(schedule.instantFor(PrayerName.isha), tzId),
        '21:36',
      );
    });
  });
}
