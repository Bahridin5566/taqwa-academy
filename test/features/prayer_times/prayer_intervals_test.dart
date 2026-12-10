import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_calendar_validator.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_month_calendar.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_schedule_builder.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/shuroiulamo_response_parser.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_notification_planner.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_calculator.dart';
import 'package:taqwa_academy/features/prayer_times/domain/daily_prayer_schedule.dart';
import 'package:taqwa_academy/features/prayer_times/domain/karaha_config.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_clock.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_location.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_notification_settings.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_period_type.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_schedule_source.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_time_adjustments.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;

import 'official/fixtures/july_2026_fixture.dart';

void main() {
  setUpAll(() {
    tz_data.initializeTimeZones();
    SharedPreferences.setMockInitialValues({});
  });

  const parser = ShuroiulamoResponseParser();
  const builder = OfficialScheduleBuilder();

  OfficialMonthCalendar sampleCalendar() {
    final parsed = parser.parseMonth(kJuly2026SampleRow);
    return buildOfficialMonthCalendar(
      year: 2026,
      month: 7,
      parsedDays: parsed,
      validation: const OfficialCalendarValidationResult(
        status: OfficialCalendarValidationStatus.valid,
      ),
      fetchedAt: DateTime.utc(2026, 7, 14),
      sourceUrl: 'https://shuroiulamo.tj',
    );
  }

  DailyPrayerSchedule dushanbeDay({int offsetMinutes = 0}) {
    return builder.buildDay(
      calendar: sampleCalendar(),
      date: DateTime(2026, 7, 14),
      offsetMinutes: offsetMinutes,
      timezoneId: 'Asia/Dushanbe',
      source: PrayerScheduleSource.officialNetwork,
    )!;
  }

  String hm(DateTime instant) =>
      PrayerClock.formatTimeHm(instant, 'Asia/Dushanbe');

  group('Parser v2 intervals', () {
    test('reads start and end for each official range', () {
      final day = parser.parseMonth(kJuly2026SampleRow).first;
      expect(day.intervals.fajr.start, '03:36');
      expect(day.intervals.fajr.end, '05:08');
      expect(day.intervals.dhuhr.start, '12:40');
      expect(day.intervals.dhuhr.end, '17:58');
      expect(day.intervals.asr.start, '17:59');
      expect(day.intervals.asr.end, '19:37');
      expect(day.intervals.preMaghribKaraha.start, '19:38');
      expect(day.intervals.preMaghribKaraha.end, '19:59');
      expect(day.intervals.maghrib.start, '20:00');
      expect(day.intervals.maghrib.end, '20:40');
      expect(day.intervals.isha.start, '21:30');
      expect(day.intervals.isha.end, '03:35');
    });

    test('parser version is 2', () {
      expect(ShuroiulamoResponseParser.parserVersion, '2');
    });
  });

  group('Official interval schedule', () {
    test('Dushanbe fajr start and end', () {
      final day = dushanbeDay();
      final fajr = day.intervalForType(PrayerPeriodType.fajr)!;
      expect(hm(fajr.startInstantUtc), '03:36');
      expect(hm(fajr.endInstantUtc), '05:08');
    });

    test('Dushanbe dhuhr start and end', () {
      final day = dushanbeDay();
      final dhuhr = day.intervalForType(PrayerPeriodType.dhuhr)!;
      expect(hm(dhuhr.startInstantUtc), '12:40');
      expect(hm(dhuhr.endInstantUtc), '17:58');
    });

    test('Dushanbe asr official end', () {
      final day = dushanbeDay();
      final asr = day.intervalForType(PrayerPeriodType.asr)!;
      expect(hm(asr.startInstantUtc), '17:59');
      expect(hm(asr.endInstantUtc), '19:37');
    });

    test('official pre-maghrib karaha parsed separately', () {
      final day = dushanbeDay();
      final pre = day.intervalForType(PrayerPeriodType.preMaghribKaraha)!;
      expect(pre.isOfficial, isTrue);
      expect(hm(pre.startInstantUtc), '19:38');
      expect(hm(pre.endInstantUtc), '19:59');
    });

    test('isha ends at next day fajr from official table', () {
      final day = dushanbeDay();
      final isha = day.intervalForType(PrayerPeriodType.isha)!;
      expect(hm(isha.startInstantUtc), '21:30');
      expect(hm(isha.endInstantUtc), '03:35');
      expect(isha.endInstantUtc.isAfter(isha.startInstantUtc), isTrue);
    });

    test('Isfara applies -7 to both bounds', () {
      final dushanbe = dushanbeDay();
      final isfara = dushanbeDay(offsetMinutes: -7);
      for (final type in PrayerPeriodType.displayOrder) {
        final d = dushanbe.intervalForType(type)!;
        final i = isfara.intervalForType(type)!;
        if (d.unavailableReasonKey != null) continue;
        expect(
          i.startInstantUtc.difference(d.startInstantUtc).inMinutes,
          -7,
          reason: type.name,
        );
        expect(
          i.endInstantUtc.difference(d.endInstantUtc).inMinutes,
          -7,
          reason: type.name,
        );
      }
    });

    test('Bokhtar applies +4 to both bounds', () {
      final dushanbe = dushanbeDay();
      final bokhtar = dushanbeDay(offsetMinutes: 4);
      for (final type in [
        PrayerPeriodType.fajr,
        PrayerPeriodType.dhuhr,
        PrayerPeriodType.asr,
        PrayerPeriodType.maghrib,
        PrayerPeriodType.isha,
        PrayerPeriodType.preMaghribKaraha,
      ]) {
        final d = dushanbe.intervalForType(type)!;
        final b = bokhtar.intervalForType(type)!;
        expect(b.startInstantUtc.difference(d.startInstantUtc).inMinutes, 4);
        expect(b.endInstantUtc.difference(d.endInstantUtc).inMinutes, 4);
      }
    });

    test('sunrise karaha uses configured duration', () {
      final day = dushanbeDay();
      final sunrise = day.intervalForType(PrayerPeriodType.sunriseKaraha)!;
      expect(sunrise.isOfficial, isFalse);
      expect(sunrise.source, PrayerScheduleSource.calculated);
      expect(
        sunrise.endInstantUtc.difference(sunrise.startInstantUtc).inMinutes,
        KarahaConfig.sunriseKarahaDurationMinutes,
      );
      expect(hm(sunrise.startInstantUtc), '05:08');
      expect(hm(sunrise.endInstantUtc), '05:28');
    });

    test('zenith karaha ends at dhuhr start', () {
      final day = dushanbeDay();
      final zenith = day.intervalForType(PrayerPeriodType.solarZenithKaraha)!;
      final dhuhr = day.intervalForType(PrayerPeriodType.dhuhr)!;
      expect(zenith.endInstantUtc, dhuhr.startInstantUtc);
      expect(
        zenith.endInstantUtc.difference(zenith.startInstantUtc).inMinutes,
        KarahaConfig.solarZenithKarahaMinutes,
      );
    });

    test('computed adjacent intervals share boundary without overlap', () {
      final day = dushanbeDay();
      final fajr = day.intervalForType(PrayerPeriodType.fajr)!;
      final sunrise = day.intervalForType(PrayerPeriodType.sunriseKaraha)!;
      final zenith = day.intervalForType(PrayerPeriodType.solarZenithKaraha)!;
      final dhuhr = day.intervalForType(PrayerPeriodType.dhuhr)!;

      expect(fajr.endsWhere(sunrise), isTrue);
      expect(zenith.endsWhere(dhuhr), isTrue);
      expect(fajr.containsInstantUtc(sunrise.startInstantUtc), isFalse);
      expect(zenith.containsInstantUtc(dhuhr.startInstantUtc), isFalse);
      expect(
        sunrise.endInstantUtc.difference(sunrise.startInstantUtc).inSeconds,
        KarahaConfig.sunriseKarahaDurationMinutes * 60,
      );
    });

    test('official HH:mm display values unchanged', () {
      final day = dushanbeDay();
      expect(
        hm(day.intervalForType(PrayerPeriodType.fajr)!.startInstantUtc),
        '03:36',
      );
      expect(
        hm(day.intervalForType(PrayerPeriodType.fajr)!.endInstantUtc),
        '05:08',
      );
      expect(
        hm(
          day
              .intervalForType(PrayerPeriodType.preMaghribKaraha)!
              .startInstantUtc,
        ),
        '19:38',
      );
      expect(
        hm(
          day.intervalForType(PrayerPeriodType.preMaghribKaraha)!.endInstantUtc,
        ),
        '19:59',
      );
    });
  });

  group('Astronomical fallback intervals', () {
    test('pre-maghrib karaha computed from maghrib minus 22 minutes', () {
      const calculator = PrayerTimesCalculator();
      final day = calculator.calculateDay(
        location: PrayerLocation(
          latitude: 55.75,
          longitude: 37.62,
          cityName: 'Moscow',
          countryName: 'Russia',
          timezoneId: 'Europe/Moscow',
          updatedAt: DateTime.utc(2026, 7, 14),
          source: PrayerLocationSource.manual,
        ),
        settings: const PrayerCalculationSettings(),
        adjustments: const PrayerTimeAdjustments(),
        date: DateTime(2026, 7, 14),
      );
      final pre = day.intervalForType(PrayerPeriodType.preMaghribKaraha)!;
      final maghrib = day.intervalForType(PrayerPeriodType.maghrib)!;
      expect(pre.unavailableReasonKey, isNull);
      expect(pre.isOfficial, isFalse);
      expect(pre.source, PrayerScheduleSource.calculated);
      expect(pre.endInstantUtc, maghrib.startInstantUtc);
      expect(
        pre.startInstantUtc,
        maghrib.startInstantUtc.subtract(const Duration(minutes: 22)),
      );
    });

    test('worship intervals use astronomical source', () {
      const calculator = PrayerTimesCalculator();
      final day = calculator.calculateDay(
        location: PrayerLocation(
          latitude: 55.75,
          longitude: 37.62,
          cityName: 'Moscow',
          countryName: 'Russia',
          timezoneId: 'Europe/Moscow',
          updatedAt: DateTime.utc(2026, 7, 14),
          source: PrayerLocationSource.manual,
        ),
        settings: const PrayerCalculationSettings(),
        adjustments: const PrayerTimeAdjustments(),
        date: DateTime(2026, 7, 14),
      );
      for (final type in PrayerPeriodType.displayOrder) {
        if (type.isKaraha) continue;
        final interval = day.intervalForType(type)!;
        expect(interval.source, PrayerScheduleSource.astronomical);
      }
    });
  });

  group('Notifications', () {
    test('karaha intervals do not plan notifications', () {
      const planner = PrayerNotificationPlanner();
      final day = dushanbeDay();
      final planned = planner.plan(
        schedules: [day],
        settings: const PrayerNotificationSettings(
          masterEnabled: true,
          fajr: PrayerNotificationPreference(enabled: true),
          dhuhr: PrayerNotificationPreference(enabled: true),
          asr: PrayerNotificationPreference(enabled: true),
          maghrib: PrayerNotificationPreference(enabled: true),
          isha: PrayerNotificationPreference(enabled: true),
        ),
        timezoneId: 'Asia/Dushanbe',
        nowLocal: tz.TZDateTime(
          tz.getLocation('Asia/Dushanbe'),
          2026,
          7,
          14,
          0,
        ),
        daysAhead: 1,
      );
      expect(planned, hasLength(5));
      expect(planned.map((p) => p.prayer), PrayerName.worshipPrayers);
    });
  });

  group('Cache migration', () {
    test('legacy schedule json without intervals loads safely', () {
      final json = {
        'date': '2026-07-14',
        'entries': [
          {
            'name': 'fajr',
            'timeUtcMs':
                DateTime.utc(2026, 7, 13, 22, 36).millisecondsSinceEpoch,
          },
        ],
      };
      final schedule = DailyPrayerSchedule.fromJson(json);
      expect(schedule.intervals, isEmpty);
    });

    test('schedule with intervals round-trips json', () {
      final day = dushanbeDay();
      final restored = DailyPrayerSchedule.fromJson(day.toJson());
      expect(restored.intervals.length, day.intervals.length);
      expect(
        restored.intervalForType(PrayerPeriodType.fajr)!.type,
        PrayerPeriodType.fajr,
      );
    });
  });

  group('Storage map', () {
    test('official month calendar stores interval keys', () {
      final calendar = sampleCalendar();
      final day = calendar.days['2026-07-14']!;
      expect(day['fajr_start'], '03:36');
      expect(day['fajr_end'], '05:08');
      expect(day['pre_maghrib_karaha_start'], '19:38');
    });
  });
}
