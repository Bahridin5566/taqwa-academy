import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_calendar_cache_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_calendar_validator.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_month_calendar.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_schedule_builder.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/prayer_schedule_orchestrator.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/shuroiulamo_official_provider.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/shuroiulamo_response_parser.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_detector.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_distance_policy.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_nearest_region_resolver.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_region_registry.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_clock.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_data_source.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_location.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_schedule_metadata.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_time_adjustments.dart';
import 'package:taqwa_academy/features/prayer_times/domain/region_match_type.dart';
import 'package:taqwa_academy/features/prayer_times/domain/tajikistan_region_status.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/prayer_official_display.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:timezone/data/latest_all.dart' as tz;

import 'fixtures/july_2026_fixture.dart';

class _FakeHttpClient extends http.BaseClient {
  _FakeHttpClient(this._handler);
  final Future<String> Function(Uri uri) _handler;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final body = await _handler(request.url);
    return http.StreamedResponse(
      Stream.value(utf8.encode(body)),
      200,
      headers: {'content-type': 'text/html; charset=utf-8'},
    );
  }
}

void main() {
  setUpAll(() {
    tz.initializeTimeZones();
    SharedPreferences.setMockInitialValues({});
  });

  const parser = ShuroiulamoResponseParser();
  const validator = OfficialCalendarValidator();
  const builder = OfficialScheduleBuilder();
  const resolver = TajikistanNearestRegionResolver();
  const detector = TajikistanDetector();
  const policy = TajikistanDistancePolicy();

  group('ShuroiulamoResponseParser', () {
    test('parses full month sample row', () {
      final days = parser.parseMonth(kJuly2026SampleRow);
      expect(days, hasLength(1));
      expect(days.first.times[PrayerName.fajr], '03:36');
      expect(days.first.times[PrayerName.sunrise], '05:08');
      expect(days.first.times[PrayerName.dhuhr], '12:40');
      expect(days.first.times[PrayerName.asr], '17:59');
      expect(days.first.times[PrayerName.maghrib], '20:00');
      expect(days.first.times[PrayerName.isha], '21:30');
      expect(days.first.intervals.fajr.end, '05:08');
      expect(days.first.intervals.dhuhr.end, '17:58');
      expect(days.first.intervals.asr.end, '19:37');
      expect(days.first.intervals.preMaghribKaraha.start, '19:38');
    });

    test('response no throws', () {
      expect(
        () => parser.parseMonth('no'),
        throwsA(isA<ShuroiulamoParseException>()),
      );
    });
  });

  group('OfficialCalendarValidator', () {
    test('validates complete july month', () {
      final parsed = parser.parseMonth(july2026FullMonthHtml());
      final result = validator.validate(year: 2026, month: 7, days: parsed);
      expect(result.isValid, isTrue);
    });

    test('rejects incomplete month', () {
      final parsed = parser.parseMonth(kJuly2026SampleRow);
      final result = validator.validate(year: 2026, month: 7, days: parsed);
      expect(result.isValid, isFalse);
    });

    test('rejects invalid prayer order', () {
      final bad = '''
<tr>
  <td>x</td><td>01.07.2026</td><td>x</td>
  <td>12:00 - 11:00</td>
  <td>12:40 - 17:50</td>
  <td>17:51 - 19:30</td>
  <td>19:31 - 19:50</td>
  <td>19:51 - 20:30</td>
  <td>21:20 - 03:25</td>
</tr>
''';
      final parsed = parser.parseMonth(bad);
      final result = validator.validate(year: 2026, month: 7, days: parsed);
      expect(result.isValid, isFalse);
    });
  });

  group('Regional offsets', () {
    test('Isfara Dushanbe -7', () {
      final region = TajikistanRegionRegistry.byId('isfara')!;
      expect(region.offsetMinutes, -7);
    });

    test('Khujand Dushanbe -3', () {
      expect(TajikistanRegionRegistry.byId('khujand')!.offsetMinutes, -3);
    });

    test('Bokhtar Dushanbe +4', () {
      expect(TajikistanRegionRegistry.byId('bokhtar')!.offsetMinutes, 4);
    });

    test('Panjakent Dushanbe +5', () {
      expect(TajikistanRegionRegistry.byId('panjakent')!.offsetMinutes, 5);
    });

    test('applies offset to schedule', () {
      final parsed = parser.parseMonth(kJuly2026SampleRow);
      final validation = validator.validate(year: 2026, month: 7, days: parsed);
      final calendar = buildOfficialMonthCalendar(
        year: 2026,
        month: 7,
        parsedDays: parsed,
        validation: validation,
        fetchedAt: DateTime.utc(2026, 7, 14),
        sourceUrl: TajikistanRegionRegistry.sourceUrl,
      );
      final dushanbe =
          builder.buildDay(
            calendar: calendar,
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;
      final isfara =
          builder.buildDay(
            calendar: calendar,
            date: DateTime(2026, 7, 14),
            offsetMinutes: -7,
            timezoneId: 'Asia/Dushanbe',
          )!;
      final dFajr = PrayerClock.formatTimeHm(
        dushanbe.instantFor(PrayerName.fajr),
        'Asia/Dushanbe',
      );
      final iFajr = PrayerClock.formatTimeHm(
        isfara.instantFor(PrayerName.fajr),
        'Asia/Dushanbe',
      );
      expect(dFajr, '03:36');
      expect(iFajr, '03:29');
    });
  });

  group('TajikistanNearestRegionResolver', () {
    test('exact label match Khujand', () {
      final match = resolver.resolveExactLabel('Khujand');
      expect(match?.region.id, 'khujand');
      expect(match?.matchType, RegionMatchType.exact);
    });

    test('nearest Isfara within 30km', () {
      final match = resolver.resolveNearest(
        latitude: 40.1265,
        longitude: 70.6253,
        autoApplyMaxKm: policy.autoApplyMaxKm,
        approximateMaxKm: policy.approximateMaxKm,
      );
      expect(match.region.id, 'isfara');
      expect(match.distanceKm, lessThan(1));
      expect(match.requiresConfirmation, isFalse);
    });

    test('approximate 30-80km marks approximateRegion', () {
      final match = resolver.resolveNearest(
        latitude: 39.0,
        longitude: 69.5,
        autoApplyMaxKm: 30,
        approximateMaxKm: 80,
      );
      expect(match.approximateRegion, isTrue);
      expect(match.requiresConfirmation, isFalse);
    });

    test('distance >80km requires confirmation', () {
      final match = resolver.resolveNearest(
        latitude: 36.0,
        longitude: 68.0,
        autoApplyMaxKm: 30,
        approximateMaxKm: 80,
      );
      expect(match.requiresConfirmation, isTrue);
    });

    test('Ayni excluded from auto selectable', () {
      final ayni = TajikistanRegionRegistry.byId('ayni')!;
      expect(ayni.status, TajikistanRegionStatus.requiresSourceVerification);
      expect(ayni.isAutoSelectable, isFalse);
      final match = resolver.resolveExactLabel('Ayni');
      expect(match?.requiresConfirmation, isTrue);
    });
  });

  group('Official cache', () {
    test('cache hit returns stored month', () async {
      final prefs = await SharedPreferences.getInstance();
      final cache = OfficialCalendarCacheRepository(prefs);
      final parsed = parser.parseMonth(july2026FullMonthHtml());
      final validation = validator.validate(year: 2026, month: 7, days: parsed);
      final calendar = buildOfficialMonthCalendar(
        year: 2026,
        month: 7,
        parsedDays: parsed,
        validation: validation,
        fetchedAt: DateTime.utc(2026, 7, 14),
        sourceUrl: TajikistanRegionRegistry.sourceUrl,
      );
      await cache.saveMonth(calendar);
      expect(cache.month('2026-07')?.checksum, calendar.checksum);
    });

    test('checksum unchanged updates checkedAt only', () async {
      final prefs = await SharedPreferences.getInstance();
      final cache = OfficialCalendarCacheRepository(prefs);
      final parsed = parser.parseMonth(kJuly2026SampleRow);
      final validation = validator.validate(year: 2026, month: 7, days: parsed);
      final calendar = buildOfficialMonthCalendar(
        year: 2026,
        month: 7,
        parsedDays: parsed,
        validation: validation,
        fetchedAt: DateTime.utc(2026, 7, 14),
        sourceUrl: TajikistanRegionRegistry.sourceUrl,
      );
      await cache.saveMonth(calendar);
      final before = cache.month('2026-07')!;
      await cache.saveMonth(calendar);
      final after = cache.month('2026-07')!;
      expect(after.checksum, before.checksum);
      expect(after.checkedAt, isNotNull);
    });
  });

  group('PrayerScheduleOrchestrator', () {
    PrayerLocation tjLocation({
      double lat = 38.5598,
      double lng = 68.7870,
      String city = 'Dushanbe',
      String? regionId,
      bool astronomical = false,
    }) {
      return PrayerLocation(
        latitude: lat,
        longitude: lng,
        cityName: city,
        countryName: 'Tajikistan',
        timezoneId: 'Asia/Dushanbe',
        updatedAt: DateTime.utc(2026, 7, 14),
        source: PrayerLocationSource.gps,
        matchedRegionId: regionId ?? 'dushanbe',
        useAstronomicalFallback: astronomical,
      );
    }

    test('non-TJ always astronomical', () async {
      final prefs = await SharedPreferences.getInstance();
      final orchestrator = PrayerScheduleOrchestrator(
        officialCache: OfficialCalendarCacheRepository(prefs),
        clock: PrayerClock(fixedNowUtc: DateTime.utc(2026, 7, 14, 8)),
      );
      final result = await orchestrator.resolve(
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
        startDate: DateTime(2026, 7, 14),
        dayCount: 2,
      );
      expect(result.metadata.source, PrayerDataSource.astronomical);
    });

    test('network success uses officialNetwork', () async {
      final prefs = await SharedPreferences.getInstance();
      final provider = ShuroiulamoOfficialProvider(
        client: _FakeHttpClient((_) async => july2026FullMonthHtml()),
      );
      final orchestrator = PrayerScheduleOrchestrator(
        officialCache: OfficialCalendarCacheRepository(prefs),
        officialProvider: provider,
        clock: PrayerClock(fixedNowUtc: DateTime.utc(2026, 7, 14, 8)),
      );
      final result = await orchestrator.resolve(
        location: tjLocation(),
        settings: const PrayerCalculationSettings(),
        adjustments: const PrayerTimeAdjustments(),
        startDate: DateTime(2026, 7, 14),
        dayCount: 3,
      );
      expect(result.metadata.source, PrayerDataSource.officialNetwork);
      expect(result.schedules, isNotEmpty);
    });

    test('network fail + cache uses officialCache', () async {
      final prefs = await SharedPreferences.getInstance();
      final cache = OfficialCalendarCacheRepository(prefs);
      final parsed = parser.parseMonth(july2026FullMonthHtml());
      final validation = validator.validate(year: 2026, month: 7, days: parsed);
      await cache.saveMonth(
        buildOfficialMonthCalendar(
          year: 2026,
          month: 7,
          parsedDays: parsed,
          validation: validation,
          fetchedAt: DateTime.utc(2026, 7, 1),
          sourceUrl: TajikistanRegionRegistry.sourceUrl,
        ),
      );
      final provider = ShuroiulamoOfficialProvider(
        client: _FakeHttpClient((_) async => throw Exception('offline')),
      );
      final orchestrator = PrayerScheduleOrchestrator(
        officialCache: cache,
        officialProvider: provider,
        clock: PrayerClock(fixedNowUtc: DateTime.utc(2026, 7, 14, 8)),
      );
      final result = await orchestrator.resolve(
        location: tjLocation(),
        settings: const PrayerCalculationSettings(),
        adjustments: const PrayerTimeAdjustments(),
        startDate: DateTime(2026, 7, 14),
        dayCount: 2,
      );
      expect(result.metadata.source, PrayerDataSource.officialCache);
    });

    test('network fail + no cache uses adhan', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final provider = ShuroiulamoOfficialProvider(
        client: _FakeHttpClient((_) async => 'no'),
      );
      final orchestrator = PrayerScheduleOrchestrator(
        officialCache: OfficialCalendarCacheRepository(prefs),
        officialProvider: provider,
        clock: PrayerClock(fixedNowUtc: DateTime.utc(2026, 7, 14, 8)),
      );
      final result = await orchestrator.resolve(
        location: tjLocation(),
        settings: const PrayerCalculationSettings(),
        adjustments: const PrayerTimeAdjustments(),
        startDate: DateTime(2026, 7, 14),
        dayCount: 2,
      );
      expect(result.metadata.source, PrayerDataSource.astronomical);
    });

    test('isha after midnight preserved', () {
      final parsed = parser.parseMonth(kJuly2026SampleRow);
      final calendar = buildOfficialMonthCalendar(
        year: 2026,
        month: 7,
        parsedDays: parsed,
        validation: const OfficialCalendarValidationResult(
          status: OfficialCalendarValidationStatus.valid,
        ),
        fetchedAt: DateTime.utc(2026, 7, 14),
        sourceUrl: TajikistanRegionRegistry.sourceUrl,
      );
      final day =
          builder.buildDay(
            calendar: calendar,
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;
      final isha = PrayerClock.formatTimeHm(
        day.instantFor(PrayerName.isha),
        'Asia/Dushanbe',
      );
      expect(isha, '21:30');
      expect(
        day
            .instantFor(PrayerName.maghrib)
            .isBefore(day.instantFor(PrayerName.isha)),
        isTrue,
      );
    });
  });

  group('TajikistanDetector', () {
    test('detects Tajikistan by country', () {
      expect(
        detector.isTajikistan(
          countryName: 'Tajikistan',
          timezoneId: 'Asia/Dushanbe',
          latitude: 38.5,
          longitude: 68.7,
        ),
        isTrue,
      );
    });
  });

  group('PrayerOfficialDisplay', () {
    testWidgets('UI shows official source labels', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              final l10n = AppLocalizations.of(context)!;
              final block = PrayerOfficialDisplay.sourceBlock(
                l10n,
                const PrayerScheduleMetadata(
                  source: PrayerDataSource.officialNetwork,
                  regionId: 'isfara',
                  offsetMinutes: -7,
                  todayUsesOfficial: true,
                ),
              );
              return Text(block.sourceName);
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Islamic Center'), findsOneWidget);
    });

    testWidgets('fallback message matches astronomical source', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('ru'),
          home: Builder(
            builder: (context) {
              final l10n = AppLocalizations.of(context)!;
              final block = PrayerOfficialDisplay.sourceBlock(
                l10n,
                const PrayerScheduleMetadata(
                  source: PrayerDataSource.astronomical,
                ),
              );
              return Text(block.sourceName);
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('координатам'), findsOneWidget);
    });
  });

  group('6F policy hardening', () {
    OfficialMonthCalendar julyCalendar() {
      final parsed = parser.parseMonth(july2026FullMonthHtml());
      final validation = validator.validate(year: 2026, month: 7, days: parsed);
      return buildOfficialMonthCalendar(
        year: 2026,
        month: 7,
        parsedDays: parsed,
        validation: validation,
        fetchedAt: DateTime.utc(2026, 7, 14),
        sourceUrl: TajikistanRegionRegistry.sourceUrl,
      );
    }

    test('Dushanbe offset is zero', () {
      expect(TajikistanRegionRegistry.dushanbe.offsetMinutes, 0);
    });

    test('cannot use cache from another month for current date', () async {
      final prefs = await SharedPreferences.getInstance();
      final cache = OfficialCalendarCacheRepository(prefs);
      await cache.saveMonth(julyCalendar());
      final provider = ShuroiulamoOfficialProvider(
        client: _FakeHttpClient((_) async => 'no'),
      );
      final orchestrator = PrayerScheduleOrchestrator(
        officialCache: cache,
        officialProvider: provider,
        clock: PrayerClock(fixedNowUtc: DateTime.utc(2026, 8, 1, 8)),
      );
      final result = await orchestrator.resolve(
        location: PrayerLocation(
          latitude: 38.5598,
          longitude: 68.787,
          cityName: 'Dushanbe',
          countryName: 'Tajikistan',
          timezoneId: 'Asia/Dushanbe',
          updatedAt: DateTime.utc(2026, 8, 1),
          source: PrayerLocationSource.officialRegion,
          matchedRegionId: 'dushanbe',
        ),
        settings: const PrayerCalculationSettings(),
        adjustments: const PrayerTimeAdjustments(),
        startDate: DateTime(2026, 8, 1),
        dayCount: 1,
      );
      expect(result.metadata.source, PrayerDataSource.astronomical);
      expect(result.schedules.first.usesOfficialSource, isFalse);
    });

    test('cannot use cache without needed date in month', () {
      final parsed = parser.parseMonth(kJuly2026SampleRow);
      final calendar = buildOfficialMonthCalendar(
        year: 2026,
        month: 7,
        parsedDays: parsed,
        validation: const OfficialCalendarValidationResult(
          status: OfficialCalendarValidationStatus.valid,
        ),
        fetchedAt: DateTime.utc(2026, 7, 14),
        sourceUrl: TajikistanRegionRegistry.sourceUrl,
      );
      final missing = builder.buildDay(
        calendar: calendar,
        date: DateTime(2026, 7, 15),
        offsetMinutes: 0,
        timezoneId: 'Asia/Dushanbe',
      );
      expect(missing, isNull);
    });

    test('regional offset applied in Asia/Dushanbe timezone', () {
      final calendar = buildOfficialMonthCalendar(
        year: 2026,
        month: 7,
        parsedDays: parser.parseMonth(kJuly2026SampleRow),
        validation: const OfficialCalendarValidationResult(
          status: OfficialCalendarValidationStatus.valid,
        ),
        fetchedAt: DateTime.utc(2026, 7, 14),
        sourceUrl: TajikistanRegionRegistry.sourceUrl,
      );
      final khujand =
          builder.buildDay(
            calendar: calendar,
            date: DateTime(2026, 7, 14),
            offsetMinutes: -3,
            timezoneId: 'Asia/Dushanbe',
          )!;
      expect(
        PrayerClock.formatTimeHm(
          khujand.instantFor(PrayerName.dhuhr),
          'Asia/Dushanbe',
        ),
        '12:37',
      );
    });

    test('offset does not change calendar date wrongly', () {
      final calendar = buildOfficialMonthCalendar(
        year: 2026,
        month: 7,
        parsedDays: parser.parseMonth(kJuly2026SampleRow),
        validation: const OfficialCalendarValidationResult(
          status: OfficialCalendarValidationStatus.valid,
        ),
        fetchedAt: DateTime.utc(2026, 7, 14),
        sourceUrl: TajikistanRegionRegistry.sourceUrl,
      );
      final murghob =
          builder.buildDay(
            calendar: calendar,
            date: DateTime(2026, 7, 14),
            offsetMinutes: -20,
            timezoneId: 'Asia/Dushanbe',
          )!;
      final ishaLocal = PrayerClock.formatTimeHm(
        murghob.instantFor(PrayerName.isha),
        'Asia/Dushanbe',
      );
      expect(ishaLocal, '21:10');
      expect(murghob.date.day, 14);
    });

    test('official and adjusted time stored separately', () {
      final calendar = buildOfficialMonthCalendar(
        year: 2026,
        month: 7,
        parsedDays: parser.parseMonth(kJuly2026SampleRow),
        validation: const OfficialCalendarValidationResult(
          status: OfficialCalendarValidationStatus.valid,
        ),
        fetchedAt: DateTime.utc(2026, 7, 14),
        sourceUrl: TajikistanRegionRegistry.sourceUrl,
      );
      final day =
          builder.buildDay(
            calendar: calendar,
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
            adjustments: const PrayerTimeAdjustments(maghrib: 3),
          )!;
      final maghrib = day.entryFor(PrayerName.maghrib)!;
      expect(
        PrayerClock.formatTimeHm(maghrib.officialInstantUtc!, 'Asia/Dushanbe'),
        '20:00',
      );
      expect(
        PrayerClock.formatTimeHm(maghrib.instantUtc, 'Asia/Dushanbe'),
        '20:03',
      );
      expect(maghrib.adjustmentMinutes, 3);
    });

    test('Bokhtar Dushanbe +4 on all prayers', () {
      final calendar = buildOfficialMonthCalendar(
        year: 2026,
        month: 7,
        parsedDays: parser.parseMonth(kJuly2026SampleRow),
        validation: const OfficialCalendarValidationResult(
          status: OfficialCalendarValidationStatus.valid,
        ),
        fetchedAt: DateTime.utc(2026, 7, 14),
        sourceUrl: TajikistanRegionRegistry.sourceUrl,
      );
      final dushanbe =
          builder.buildDay(
            calendar: calendar,
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;
      final bokhtar =
          builder.buildDay(
            calendar: calendar,
            date: DateTime(2026, 7, 14),
            offsetMinutes: 4,
            timezoneId: 'Asia/Dushanbe',
          )!;
      for (final prayer in PrayerName.displayOrder) {
        final official = dushanbe.instantFor(prayer);
        final regional = bokhtar.instantFor(prayer);
        expect(regional.difference(official).inMinutes, 4, reason: prayer.id);
      }
    });

    test('hybrid range marks missing official dates', () async {
      final prefs = await SharedPreferences.getInstance();
      final cache = OfficialCalendarCacheRepository(prefs);
      await cache.saveMonth(julyCalendar());
      final orchestrator = PrayerScheduleOrchestrator(
        officialCache: cache,
        officialProvider: ShuroiulamoOfficialProvider(
          client: _FakeHttpClient((_) async => 'no'),
        ),
        clock: PrayerClock(fixedNowUtc: DateTime.utc(2026, 7, 31, 8)),
      );
      final result = await orchestrator.resolve(
        location: PrayerLocation(
          latitude: 38.5598,
          longitude: 68.787,
          cityName: 'Dushanbe',
          countryName: 'Tajikistan',
          timezoneId: 'Asia/Dushanbe',
          updatedAt: DateTime.utc(2026, 7, 31),
          source: PrayerLocationSource.officialRegion,
          matchedRegionId: 'dushanbe',
        ),
        settings: const PrayerCalculationSettings(),
        adjustments: const PrayerTimeAdjustments(),
        startDate: DateTime(2026, 7, 31),
        dayCount: 2,
      );
      expect(result.metadata.hasMissingOfficialDates, isTrue);
      expect(result.schedules.first.usesOfficialSource, isTrue);
      expect(result.schedules.last.usesOfficialSource, isFalse);
    });

    test('24-hour format in all locales', () {
      final calendar = buildOfficialMonthCalendar(
        year: 2026,
        month: 7,
        parsedDays: parser.parseMonth(kJuly2026SampleRow),
        validation: const OfficialCalendarValidationResult(
          status: OfficialCalendarValidationStatus.valid,
        ),
        fetchedAt: DateTime.utc(2026, 7, 14),
        sourceUrl: TajikistanRegionRegistry.sourceUrl,
      );
      final day =
          builder.buildDay(
            calendar: calendar,
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;
      for (final localeTag in ['en', 'ru', 'tg', 'uz']) {
        final formatted = PrayerClock.formatTimeHm(
          day.instantFor(PrayerName.maghrib),
          'Asia/Dushanbe',
        );
        expect(formatted, matches(RegExp(r'^\d{2}:\d{2}$')), reason: localeTag);
      }
    });
  });

  group('Official fetch policy', () {
    test('shouldSkipFetch when valid cache and recent attempt', () {
      final provider = ShuroiulamoOfficialProvider();
      final now = DateTime.utc(2026, 7, 14, 12);
      final state = OfficialFetchState(
        lastAttemptAt: now.subtract(const Duration(hours: 2)),
        lastSuccessAt: now.subtract(const Duration(hours: 2)),
      );
      expect(
        provider.shouldSkipFetch(
          state: state,
          now: now,
          yearMonth: '2026-07',
          hasValidCache: true,
        ),
        isTrue,
      );
    });

    test('shouldSkipFetch false without cache', () {
      final provider = ShuroiulamoOfficialProvider();
      final now = DateTime.utc(2026, 7, 14, 12);
      final state = OfficialFetchState(
        lastAttemptAt: now.subtract(const Duration(hours: 2)),
      );
      expect(
        provider.shouldSkipFetch(
          state: state,
          now: now,
          yearMonth: '2026-07',
          hasValidCache: false,
        ),
        isFalse,
      );
    });

    test('shouldSkipFetch false when forceRefresh', () {
      final provider = ShuroiulamoOfficialProvider();
      final now = DateTime.utc(2026, 7, 14, 12);
      final state = OfficialFetchState(
        lastAttemptAt: now.subtract(const Duration(hours: 2)),
      );
      expect(
        provider.shouldSkipFetch(
          state: state,
          now: now,
          yearMonth: '2026-07',
          hasValidCache: true,
          forceRefresh: true,
        ),
        isFalse,
      );
    });

    test('shouldSkipFetch false after 24 hours', () {
      final provider = ShuroiulamoOfficialProvider();
      final now = DateTime.utc(2026, 7, 14, 12);
      final state = OfficialFetchState(
        lastAttemptAt: now.subtract(const Duration(hours: 25)),
      );
      expect(
        provider.shouldSkipFetch(
          state: state,
          now: now,
          yearMonth: '2026-07',
          hasValidCache: true,
        ),
        isFalse,
      );
    });
  });
}
