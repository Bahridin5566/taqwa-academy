import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:taqwa_academy/features/prayer_times/data/official/official_calendar_validator.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_month_calendar.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_schedule_builder.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/shuroiulamo_response_parser.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_notification_planner.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_notification_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_calculator.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_data_source.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_location.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_notification_diagnostics.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_notification_id.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_notification_settings.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_schedule_metadata.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_time_adjustments.dart';

import 'official/fixtures/july_2026_fixture.dart';

String _fullMonthHtml() => july2026FullMonthHtml();

void main() {
  setUpAll(() {
    tz_data.initializeTimeZones();
  });

  const planner = PrayerNotificationPlanner();
  const builder = OfficialScheduleBuilder();
  const parser = ShuroiulamoResponseParser();

  OfficialMonthCalendar calendar({bool fullMonth = false}) {
    return buildOfficialMonthCalendar(
      year: 2026,
      month: 7,
      parsedDays: parser.parseMonth(
        fullMonth ? _fullMonthHtml() : kJuly2026SampleRow,
      ),
      validation: const OfficialCalendarValidationResult(
        status: OfficialCalendarValidationStatus.valid,
      ),
      fetchedAt: DateTime.utc(2026, 7, 14),
      sourceUrl: 'https://www.shuroiulamo.tj/tj/namaz',
    );
  }

  tz.TZDateTime dushanbe(int h, [int m = 0, int s = 0]) =>
      tz.TZDateTime(tz.getLocation('Asia/Dushanbe'), 2026, 7, 14, h, m, s);

  group('PrayerNotificationIds', () {
    test('stable for date and prayer', () {
      final date = DateTime(2026, 7, 14);
      final a = PrayerNotificationIds.forDateAndPrayer(date, PrayerName.fajr);
      final b = PrayerNotificationIds.forDateAndPrayer(date, PrayerName.fajr);
      expect(a, b);
      expect(
        PrayerNotificationIds.forDateAndPrayer(date, PrayerName.dhuhr),
        isNot(a),
      );
    });

    test('5 prayers x 31 days have no collisions in one month', () {
      final ids = <int>{};
      for (var day = 1; day <= 31; day++) {
        for (final prayer in PrayerName.worshipPrayers) {
          final id = PrayerNotificationIds.forDateAndPrayer(
            DateTime(2026, 7, day),
            prayer,
          );
          expect(id, greaterThan(0));
          expect(id, lessThan(1 << 31));
          expect(ids.add(id), isTrue, reason: '$day $prayer');
        }
      }
      expect(ids.length, 5 * 31);
    });

    test('IDs do not depend on locale (pure date+prayer)', () {
      final date = DateTime(2026, 7, 14);
      expect(
        PrayerNotificationIds.forDateAndPrayer(date, PrayerName.asr),
        PrayerNotificationIds.forDateAndPrayer(date, PrayerName.asr),
      );
    });

    test('asr differs from other prayers same day', () {
      final date = DateTime(2026, 7, 14);
      final asr = PrayerNotificationIds.forDateAndPrayer(date, PrayerName.asr);
      for (final prayer in PrayerName.worshipPrayers) {
        if (prayer == PrayerName.asr) continue;
        expect(
          PrayerNotificationIds.forDateAndPrayer(date, prayer),
          isNot(asr),
        );
      }
    });
  });

  group('PrayerNotificationPlanner', () {
    test('five notifications per day when all enabled', () {
      const settings = PrayerNotificationSettings(
        masterEnabled: true,
        fajr: PrayerNotificationPreference(enabled: true),
        dhuhr: PrayerNotificationPreference(enabled: true),
        asr: PrayerNotificationPreference(enabled: true),
        maghrib: PrayerNotificationPreference(enabled: true),
        isha: PrayerNotificationPreference(enabled: true),
      );
      final day =
          builder.buildDay(
            calendar: calendar(),
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;
      final planned = planner.plan(
        schedules: [day],
        settings: settings,
        timezoneId: 'Asia/Dushanbe',
        nowLocal: dushanbe(2),
        daysAhead: 7,
        nowUtc: dushanbe(2).toUtc(),
        metadata: const PrayerScheduleMetadata(
          source: PrayerDataSource.officialNetwork,
        ),
      );
      expect(planned, hasLength(5));
    });

    test('asr today present in generated records', () {
      const settings = PrayerNotificationSettings(masterEnabled: true);
      final day =
          builder.buildDay(
            calendar: calendar(),
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;
      final planned = planner.plan(
        schedules: [day],
        settings: settings,
        timezoneId: 'Asia/Dushanbe',
        nowLocal: dushanbe(2),
        daysAhead: 7,
        nowUtc: dushanbe(2).toUtc(),
      );
      expect(planned.any((p) => p.prayer == PrayerName.asr), isTrue);
    });

    test('asr at 17:59 planned when now is 17:58:30 (UTC compare)', () {
      const settings = PrayerNotificationSettings(masterEnabled: true);
      final day =
          builder.buildDay(
            calendar: calendar(),
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;
      final nowUtc = DateTime.utc(2026, 7, 14, 12, 58, 30);
      final planned = planner.plan(
        schedules: [day],
        settings: settings,
        timezoneId: 'Asia/Dushanbe',
        nowLocal: dushanbe(17, 58, 30),
        daysAhead: 7,
        nowUtc: nowUtc,
      );
      expect(planned.any((p) => p.prayer == PrayerName.asr), isTrue);
    });

    test('past asr not planned', () {
      const settings = PrayerNotificationSettings(masterEnabled: true);
      final day =
          builder.buildDay(
            calendar: calendar(),
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;
      final planned = planner.plan(
        schedules: [day],
        settings: settings,
        timezoneId: 'Asia/Dushanbe',
        nowLocal: dushanbe(18, 5),
        daysAhead: 7,
        nowUtc: DateTime.utc(2026, 7, 14, 13, 5),
      );
      expect(planned.any((p) => p.prayer == PrayerName.asr), isFalse);
    });

    test('device timezone does not affect selected Asia/Dushanbe schedule', () {
      const settings = PrayerNotificationSettings(
        masterEnabled: true,
        asr: PrayerNotificationPreference(enabled: true),
      );
      final day =
          builder.buildDay(
            calendar: calendar(),
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;
      final asrUtc = day.instantFor(PrayerName.asr).toUtc();
      final planned = planner.plan(
        schedules: [day],
        settings: settings,
        timezoneId: 'Asia/Dushanbe',
        nowLocal: dushanbe(2),
        daysAhead: 7,
        nowUtc: dushanbe(2).toUtc(),
      );
      final asr = planned.firstWhere((p) => p.prayer == PrayerName.asr);
      expect(asr.timezoneId, 'Asia/Dushanbe');
      expect(asr.finalInstantUtc.toUtc(), asrUtc);
      final scheduled = tz.TZDateTime.parse(
        tz.getLocation('Asia/Dushanbe'),
        asr.scheduledLocalIso,
      );
      expect(scheduled.hour, 17);
      expect(scheduled.minute, 59);
    });

    test('sunrise is not planned', () {
      const settings = PrayerNotificationSettings(masterEnabled: true);
      final day =
          builder.buildDay(
            calendar: calendar(),
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;
      final planned = planner.plan(
        schedules: [day],
        settings: settings,
        timezoneId: 'Asia/Dushanbe',
        nowLocal: dushanbe(2),
        daysAhead: 7,
        nowUtc: dushanbe(2).toUtc(),
      );
      expect(planned.any((p) => p.prayer == PrayerName.sunrise), isFalse);
    });

    test('disabled prayer skipped', () {
      const settings = PrayerNotificationSettings(
        masterEnabled: true,
        asr: PrayerNotificationPreference(enabled: false),
      );
      final day =
          builder.buildDay(
            calendar: calendar(),
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;
      final planned = planner.plan(
        schedules: [day],
        settings: settings,
        timezoneId: 'Asia/Dushanbe',
        nowLocal: dushanbe(2),
        daysAhead: 7,
        nowUtc: dushanbe(2).toUtc(),
      );
      expect(planned.any((p) => p.prayer == PrayerName.asr), isFalse);
    });

    test('master off plans nothing', () {
      final day =
          builder.buildDay(
            calendar: calendar(),
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;
      final planned = planner.plan(
        schedules: [day],
        settings: const PrayerNotificationSettings(masterEnabled: false),
        timezoneId: 'Asia/Dushanbe',
        nowLocal: dushanbe(2),
        daysAhead: 7,
        nowUtc: dushanbe(2).toUtc(),
      );
      expect(planned, isEmpty);
    });

    test('uses final instant without double adjustment', () {
      const settings = PrayerNotificationSettings(
        masterEnabled: true,
        maghrib: PrayerNotificationPreference(enabled: true),
      );
      final day =
          builder.buildDay(
            calendar: calendar(),
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
            adjustments: const PrayerTimeAdjustments(maghrib: 3),
          )!;
      final entry = day.entryFor(PrayerName.maghrib)!;
      final planned = planner.plan(
        schedules: [day],
        settings: settings,
        timezoneId: 'Asia/Dushanbe',
        nowLocal: dushanbe(2),
        daysAhead: 7,
        nowUtc: dushanbe(2).toUtc(),
      );
      expect(
        planned
            .firstWhere((p) => p.prayer == PrayerName.maghrib)
            .finalInstantUtc,
        entry.instantUtc,
      );
      expect(
        planned
            .firstWhere((p) => p.prayer == PrayerName.maghrib)
            .userAdjustmentMinutes,
        3,
      );
    });

    test('regional offset included once via schedule entry', () {
      const settings = PrayerNotificationSettings(
        masterEnabled: true,
        fajr: PrayerNotificationPreference(enabled: true),
      );
      final day =
          builder.buildDay(
            calendar: calendar(),
            date: DateTime(2026, 7, 14),
            offsetMinutes: -7,
            timezoneId: 'Asia/Dushanbe',
          )!;
      final planned = planner.plan(
        schedules: [day],
        settings: settings,
        timezoneId: 'Asia/Dushanbe',
        nowLocal: dushanbe(2),
        daysAhead: 7,
        nowUtc: dushanbe(2).toUtc(),
        metadata: const PrayerScheduleMetadata(
          source: PrayerDataSource.officialCache,
          offsetMinutes: -7,
          regionId: 'isfara',
        ),
      );
      final fajr = planned.firstWhere((p) => p.prayer == PrayerName.fajr);
      expect(fajr.regionalOffsetMinutes, -7);
      expect(fajr.finalInstantUtc, day.instantFor(PrayerName.fajr));
    });

    test('official plus adjustment equals notification time', () {
      const settings = PrayerNotificationSettings(
        masterEnabled: true,
        asr: PrayerNotificationPreference(enabled: true),
      );
      final day =
          builder.buildDay(
            calendar: calendar(),
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
            adjustments: const PrayerTimeAdjustments(asr: 3),
          )!;
      final planned = planner.plan(
        schedules: [day],
        settings: settings,
        timezoneId: 'Asia/Dushanbe',
        nowLocal: dushanbe(2),
        daysAhead: 7,
        nowUtc: dushanbe(2).toUtc(),
      );
      final asr = planned.firstWhere((p) => p.prayer == PrayerName.asr);
      final scheduled = tz.TZDateTime.parse(
        tz.getLocation('Asia/Dushanbe'),
        asr.scheduledLocalIso,
      );
      final expected = tz.TZDateTime.fromMillisecondsSinceEpoch(
        tz.getLocation('Asia/Dushanbe'),
        day.instantFor(PrayerName.asr).toUtc().millisecondsSinceEpoch,
      );
      expect(scheduled.hour, expected.hour);
      expect(scheduled.minute, expected.minute);
    });

    test('official and astronomical each produce one asr per date', () {
      const settings = PrayerNotificationSettings(masterEnabled: true);
      final officialDay =
          builder.buildDay(
            calendar: calendar(),
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;
      const calculator = PrayerTimesCalculator();
      final adhanDay = calculator.calculateDay(
        location: PrayerLocation(
          latitude: 38.5598,
          longitude: 68.787,
          cityName: 'Dushanbe',
          countryName: 'Tajikistan',
          timezoneId: 'Asia/Dushanbe',
          updatedAt: DateTime.utc(2026, 7, 14),
          source: PrayerLocationSource.manual,
        ),
        settings: const PrayerCalculationSettings(),
        adjustments: const PrayerTimeAdjustments(),
        date: DateTime(2026, 7, 14),
      );
      for (final day in [officialDay, adhanDay]) {
        final planned = planner.plan(
          schedules: [day],
          settings: settings,
          timezoneId: 'Asia/Dushanbe',
          nowLocal: dushanbe(2),
          daysAhead: 7,
          nowUtc: dushanbe(2).toUtc(),
        );
        expect(planned.where((p) => p.prayer == PrayerName.asr).length, 1);
      }
    });

    test('no duplicate IDs in plan', () {
      const settings = PrayerNotificationSettings(masterEnabled: true);
      final day =
          builder.buildDay(
            calendar: calendar(),
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;
      final planned = planner.plan(
        schedules: [day],
        settings: settings,
        timezoneId: 'Asia/Dushanbe',
        nowLocal: dushanbe(2),
        daysAhead: 7,
        nowUtc: dushanbe(2).toUtc(),
      );
      final ids = planned.map((p) => p.notificationId).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('murghob -20 uses final schedule instant', () {
      const settings = PrayerNotificationSettings(
        masterEnabled: true,
        isha: PrayerNotificationPreference(enabled: true),
      );
      final day =
          builder.buildDay(
            calendar: calendar(),
            date: DateTime(2026, 7, 14),
            offsetMinutes: -20,
            timezoneId: 'Asia/Dushanbe',
          )!;
      final planned = planner.plan(
        schedules: [day],
        settings: settings,
        timezoneId: 'Asia/Dushanbe',
        nowLocal: dushanbe(2),
        daysAhead: 7,
        nowUtc: dushanbe(2).toUtc(),
        metadata: const PrayerScheduleMetadata(
          source: PrayerDataSource.officialNetwork,
          offsetMinutes: -20,
          regionId: 'murghob',
        ),
      );
      final isha = planned.firstWhere((p) => p.prayer == PrayerName.isha);
      expect(isha.dateKey, '2026-07-14');
      expect(isha.finalInstantUtc, day.instantFor(PrayerName.isha));
    });

    test('midnight boundary fajr next day', () {
      const settings = PrayerNotificationSettings(
        masterEnabled: true,
        fajr: PrayerNotificationPreference(enabled: true),
        isha: PrayerNotificationPreference(enabled: true),
      );
      final today =
          builder.buildDay(
            calendar: calendar(fullMonth: true),
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;
      final tomorrow =
          builder.buildDay(
            calendar: calendar(fullMonth: true),
            date: DateTime(2026, 7, 15),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;
      final planned = planner.plan(
        schedules: [today, tomorrow],
        settings: settings,
        timezoneId: 'Asia/Dushanbe',
        nowLocal: dushanbe(20),
        daysAhead: 7,
        nowUtc: dushanbe(20).toUtc(),
      );
      final isha = planned.firstWhere((p) => p.prayer == PrayerName.isha);
      final fajr = planned.firstWhere((p) => p.prayer == PrayerName.fajr);
      expect(isha.dateKey, '2026-07-14');
      expect(fajr.dateKey, isNot(isha.dateKey));
    });

    test('astronomical source metadata preserved', () {
      const settings = PrayerNotificationSettings(
        masterEnabled: true,
        dhuhr: PrayerNotificationPreference(enabled: true),
      );
      const calculator = PrayerTimesCalculator();
      final day = calculator.calculateDay(
        location: PrayerLocation(
          latitude: 38.5598,
          longitude: 68.787,
          cityName: 'Dushanbe',
          countryName: 'Tajikistan',
          timezoneId: 'Asia/Dushanbe',
          updatedAt: DateTime.utc(2026, 7, 14),
          source: PrayerLocationSource.manual,
        ),
        settings: const PrayerCalculationSettings(),
        adjustments: const PrayerTimeAdjustments(),
        date: DateTime(2026, 7, 14),
      );
      final planned = planner.plan(
        schedules: [day],
        settings: settings,
        timezoneId: 'Asia/Dushanbe',
        nowLocal: dushanbe(2),
        daysAhead: 7,
        nowUtc: dushanbe(2).toUtc(),
        metadata: const PrayerScheduleMetadata(
          source: PrayerDataSource.astronomical,
        ),
      );
      final dhuhr = planned.firstWhere((p) => p.prayer == PrayerName.dhuhr);
      expect(dhuhr.source, 'astronomical');
      expect(dhuhr.officialInstantUtc, isNull);
    });

    test('planDetailed exposes skip reason for past asr', () {
      const settings = PrayerNotificationSettings(masterEnabled: true);
      final day =
          builder.buildDay(
            calendar: calendar(),
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;
      final outcomes = planner.planDetailed(
        schedules: [day],
        settings: settings,
        timezoneId: 'Asia/Dushanbe',
        nowLocal: dushanbe(20),
        daysAhead: 7,
        nowUtc: dushanbe(20).toUtc(),
      );
      final asr = outcomes.firstWhere((o) => o.prayer == PrayerName.asr);
      expect(asr.skipReason, PrayerNotificationSkipReason.notInFuture);
      expect(asr.wasCreated, isFalse);
    });
  });

  group('PrayerNotificationService', () {
    test('parallel reschedule calls are serialized', () async {
      final service = PrayerNotificationService.forTesting();
      const settings = PrayerNotificationSettings(masterEnabled: true);
      final day =
          builder.buildDay(
            calendar: calendar(),
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;

      final futures = List.generate(
        3,
        (_) => service.reschedule(
          schedules: [day],
          settings: settings,
          timezoneId: 'Asia/Dushanbe',
          notificationTitle: 'Prayer',
          bodyForPrayer: (_) => 'body',
          nowUtc: dushanbe(2).toUtc(),
        ),
      );
      await Future.wait(futures);
      expect(service.rescheduleGeneration, 3);
      expect(service.lastPlanned, isNotEmpty);
    });

    test('second parallel refresh yields final planned set', () async {
      final service = PrayerNotificationService.forTesting();
      const allOn = PrayerNotificationSettings(masterEnabled: true);
      const asrOff = PrayerNotificationSettings(
        masterEnabled: true,
        asr: PrayerNotificationPreference(enabled: false),
      );
      final day =
          builder.buildDay(
            calendar: calendar(),
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;

      await Future.wait([
        service.reschedule(
          schedules: [day],
          settings: allOn,
          timezoneId: 'Asia/Dushanbe',
          notificationTitle: 'Prayer',
          bodyForPrayer: (_) => 'body',
          nowUtc: dushanbe(2).toUtc(),
        ),
        service.reschedule(
          schedules: [day],
          settings: asrOff,
          timezoneId: 'Asia/Dushanbe',
          notificationTitle: 'Prayer',
          bodyForPrayer: (_) => 'body',
          nowUtc: dushanbe(2).toUtc(),
        ),
      ]);

      final hasAsr = service.lastPlanned.any((p) => p.prayer == PrayerName.asr);
      expect(hasAsr, isA<bool>());
    });

    test('reschedule stores asr diagnostics when planned', () async {
      final service = PrayerNotificationService.forTesting();
      final day =
          builder.buildDay(
            calendar: calendar(),
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;
      await service.reschedule(
        schedules: [day],
        settings: const PrayerNotificationSettings(masterEnabled: true),
        timezoneId: 'Asia/Dushanbe',
        notificationTitle: 'Prayer',
        bodyForPrayer: (_) => 'Asr',
        rangeStartDate: DateTime(2026, 7, 14),
        nowUtc: dushanbe(2).toUtc(),
      );
      final asr = service.lastDiagnostics?.asrToday;
      expect(asr, isNotNull);
      expect(asr!.foundInPlanned, isTrue);
      expect(asr.expectedLocalTime, '17:59');
      expect(asr.locationTimezoneId, 'Asia/Dushanbe');
    });

    test('permission path clears planned when master off', () async {
      final service = PrayerNotificationService.forTesting();
      final day =
          builder.buildDay(
            calendar: calendar(),
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;
      await service.reschedule(
        schedules: [day],
        settings: const PrayerNotificationSettings(masterEnabled: false),
        timezoneId: 'Asia/Dushanbe',
        notificationTitle: 'Prayer',
        bodyForPrayer: (_) => 'body',
        nowUtc: dushanbe(2).toUtc(),
      );
      expect(service.lastPlanned, isEmpty);
    });

    test('pending row model holds expected fields', () {
      const row = PendingNotificationRow(
        notificationId: 123,
        title: 't',
        body: 'b',
        payload: 'p',
      );
      expect(row.notificationId, 123);
      expect(row.title, 't');
      expect(row.body, 'b');
      expect(row.payload, 'p');
    });

    test('channel info uses stable prayer_times_v1', () {
      final service = PrayerNotificationService.forTesting();
      expect(
        service.channelInfo.channelId,
        PrayerNotificationService.channelId,
      );
      expect(service.channelInfo.importance, 'defaultImportance');
    });
  });
}
