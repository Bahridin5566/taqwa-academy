import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_location_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_calculator.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_cache_repository.dart';
import 'package:taqwa_academy/features/prayer_times/domain/current_prayer_state.dart';
import 'package:taqwa_academy/features/prayer_times/domain/daily_prayer_schedule.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_location.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_notification_settings.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_state_resolver.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_time_adjustments.dart';
import 'package:timezone/data/latest_all.dart' as tz;

void main() {
  setUpAll(() {
    tz.initializeTimeZones();
    SharedPreferences.setMockInitialValues({});
  });

  const calculator = PrayerTimesCalculator();
  const resolver = PrayerStateResolver();

  PrayerLocation city({
    required String name,
    required double lat,
    required double lng,
    required String timezoneId,
  }) {
    return PrayerLocation(
      latitude: lat,
      longitude: lng,
      cityName: name,
      countryName: 'Test',
      timezoneId: timezoneId,
      updatedAt: DateTime(2026, 7, 14),
      source: PrayerLocationSource.manual,
    );
  }

  DailyPrayerSchedule scheduleFor({
    required PrayerLocation location,
    required DateTime date,
    PrayerTimeAdjustments adjustments = const PrayerTimeAdjustments(),
  }) {
    return calculator.calculateDay(
      location: location,
      settings: const PrayerCalculationSettings(),
      adjustments: adjustments,
      date: date,
    );
  }

  group('PrayerStateResolver', () {
    test('after sunrise until dhuhr shows next dhuhr not fajr', () {
      final loc = city(
        name: 'Dushanbe',
        lat: 38.5598,
        lng: 68.7870,
        timezoneId: 'Asia/Dushanbe',
      );
      final today = scheduleFor(location: loc, date: DateTime(2026, 7, 14));
      final tomorrow = scheduleFor(location: loc, date: DateTime(2026, 7, 15));
      final sunrise = today.timeFor(PrayerName.sunrise);
      final now = sunrise.add(const Duration(minutes: 30));

      final state = resolver.resolve(
        today: today,
        tomorrow: tomorrow,
        now: now,
      );

      expect(state.mode, PrayerCardMode.waitingForNext);
      expect(state.nextPrayer, PrayerName.dhuhr);
      expect(state.currentPrayer, isNull);
    });

    test('during dhuhr period marks current dhuhr', () {
      final loc = city(
        name: 'Dushanbe',
        lat: 38.5598,
        lng: 68.7870,
        timezoneId: 'Asia/Dushanbe',
      );
      final today = scheduleFor(location: loc, date: DateTime(2026, 7, 14));
      final tomorrow = scheduleFor(location: loc, date: DateTime(2026, 7, 15));
      final dhuhr = today.timeFor(PrayerName.dhuhr);
      final now = dhuhr.add(const Duration(minutes: 5));

      final state = resolver.resolve(
        today: today,
        tomorrow: tomorrow,
        now: now,
      );

      expect(state.mode, PrayerCardMode.inPrayerPeriod);
      expect(state.currentPrayer, PrayerName.dhuhr);
      expect(state.nextPrayer, PrayerName.asr);
    });

    test('after isha until next fajr is isha period', () {
      final loc = city(
        name: 'Dushanbe',
        lat: 38.5598,
        lng: 68.7870,
        timezoneId: 'Asia/Dushanbe',
      );
      final today = scheduleFor(location: loc, date: DateTime(2026, 7, 14));
      final tomorrow = scheduleFor(location: loc, date: DateTime(2026, 7, 15));
      final isha = today.timeFor(PrayerName.isha);
      final now = isha.add(const Duration(minutes: 20));

      final state = resolver.resolve(
        today: today,
        tomorrow: tomorrow,
        now: now,
      );

      expect(state.mode, PrayerCardMode.inPrayerPeriod);
      expect(state.currentPrayer, PrayerName.isha);
      expect(state.nextPrayer, PrayerName.fajr);
    });
  });

  group('PrayerTimesCalculator', () {
    test('manual adjustments shift prayer times', () {
      final loc = city(
        name: 'Isfara',
        lat: 40.1265,
        lng: 70.6253,
        timezoneId: 'Asia/Dushanbe',
      );
      final base = scheduleFor(location: loc, date: DateTime(2026, 7, 14));
      final adjusted = scheduleFor(
        location: loc,
        date: DateTime(2026, 7, 14),
        adjustments: const PrayerTimeAdjustments(asr: 3),
      );

      final baseAsr = base.timeFor(PrayerName.asr);
      final adjAsr = adjusted.timeFor(PrayerName.asr);
      expect(adjAsr.difference(baseAsr).inMinutes, 3);
    });

    test('Hanafi Asr is later than Shafi for same day', () {
      final loc = city(
        name: 'Dushanbe',
        lat: 38.5598,
        lng: 68.7870,
        timezoneId: 'Asia/Dushanbe',
      );
      final hanafi = calculator.calculateDay(
        location: loc,
        settings: const PrayerCalculationSettings(hanafiAsr: true),
        adjustments: const PrayerTimeAdjustments(),
        date: DateTime(2026, 7, 14),
      );
      final shafi = calculator.calculateDay(
        location: loc,
        settings: const PrayerCalculationSettings(hanafiAsr: false),
        adjustments: const PrayerTimeAdjustments(),
        date: DateTime(2026, 7, 14),
      );

      expect(
        hanafi.timeFor(PrayerName.asr).isAfter(shafi.timeFor(PrayerName.asr)),
        isTrue,
      );
    });

    test('sunrise entry exists but is not worship prayer', () {
      expect(PrayerName.sunrise.isWorshipPrayer, isFalse);
      expect(PrayerName.worshipPrayers, isNot(contains(PrayerName.sunrise)));
    });

    test('tomorrow schedule differs for fajr after midnight edge', () {
      final loc = city(
        name: 'London',
        lat: 51.5074,
        lng: -0.1278,
        timezoneId: 'Europe/London',
      );
      final today = scheduleFor(location: loc, date: DateTime(2026, 7, 14));
      final tomorrow = scheduleFor(location: loc, date: DateTime(2026, 7, 15));
      expect(
        tomorrow
            .timeFor(PrayerName.fajr)
            .isAfter(today.timeFor(PrayerName.isha)),
        isTrue,
      );
    });
  });

  group('Repositories', () {
    test('location persists and reloads offline', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = PrayerLocationRepository(prefs);
      final location = PrayerLocation(
        latitude: 40.12,
        longitude: 70.62,
        cityName: 'Isfara',
        countryName: 'Tajikistan',
        timezoneId: 'Asia/Dushanbe',
        updatedAt: DateTime(2026, 7, 14),
        source: PrayerLocationSource.manual,
      );
      await repo.save(location);
      expect(repo.savedLocation?.cityName, 'Isfara');
    });

    test('cache stores 30-day schedules', () async {
      final prefs = await SharedPreferences.getInstance();
      final cache = PrayerTimesCacheRepository(prefs);
      final loc = city(
        name: 'Khujand',
        lat: 40.2826,
        lng: 69.6222,
        timezoneId: 'Asia/Dushanbe',
      );
      final schedules = calculator.calculateRange(
        location: loc,
        settings: const PrayerCalculationSettings(),
        adjustments: const PrayerTimeAdjustments(),
        startDate: DateTime(2026, 7, 1),
        dayCount: 30,
      );
      await cache.save(schedules);
      expect(cache.cachedSchedules?.length, 30);
    });
  });

  group('Notification settings', () {
    test('defaults enable all five prayers at prayer time', () {
      const settings = PrayerNotificationSettings();
      expect(settings.masterEnabled, isTrue);
      for (final name in PrayerName.displayOrder) {
        if (name == PrayerName.sunrise) continue;
        final pref = settings.forPrayer(name);
        expect(pref.enabled, isTrue);
        expect(pref.offset, PrayerNotificationOffset.atTime);
      }
    });

    test('disabled master skips all prayer prefs', () {
      const settings = PrayerNotificationSettings(
        masterEnabled: false,
        fajr: PrayerNotificationPreference(enabled: true),
      );
      expect(settings.masterEnabled, isFalse);
      expect(settings.forPrayer(PrayerName.fajr).enabled, isTrue);
    });

    test('individual prayer can be disabled', () {
      const settings = PrayerNotificationSettings(
        masterEnabled: true,
        asr: PrayerNotificationPreference(enabled: false),
      );
      expect(settings.forPrayer(PrayerName.asr).enabled, isFalse);
    });
  });
}
