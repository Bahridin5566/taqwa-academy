import 'package:taqwa_academy/features/prayer_times/data/official/official_calendar_cache_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_calendar_validator.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_month_calendar.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_schedule_builder.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/shuroiulamo_official_provider.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/shuroiulamo_response_parser.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_detector.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_distance_policy.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_nearest_region_resolver.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_region_registry.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_calculator.dart';
import 'package:taqwa_academy/features/prayer_times/domain/daily_prayer_schedule.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_clock.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_data_source.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_location.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_schedule_metadata.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_time_adjustments.dart';

class PrayerProviderResult {
  const PrayerProviderResult({
    required this.schedules,
    required this.metadata,
    this.diagnostics = const [],
  });

  final List<DailyPrayerSchedule> schedules;
  final PrayerScheduleMetadata metadata;
  final List<String> diagnostics;
}

class PrayerScheduleOrchestrator {
  PrayerScheduleOrchestrator({
    required OfficialCalendarCacheRepository officialCache,
    ShuroiulamoOfficialProvider? officialProvider,
    PrayerTimesCalculator? calculator,
    OfficialScheduleBuilder? scheduleBuilder,
    TajikistanDetector? detector,
    TajikistanNearestRegionResolver? regionResolver,
    TajikistanDistancePolicy? distancePolicy,
    PrayerClock? clock,
  }) : _officialCache = officialCache,
       _officialProvider = officialProvider ?? ShuroiulamoOfficialProvider(),
       _calculator = calculator ?? const PrayerTimesCalculator(),
       _scheduleBuilder = scheduleBuilder ?? const OfficialScheduleBuilder(),
       _detector = detector ?? const TajikistanDetector(),
       _regionResolver =
           regionResolver ?? const TajikistanNearestRegionResolver(),
       _distancePolicy = distancePolicy ?? const TajikistanDistancePolicy(),
       _clock = clock ?? const PrayerClock();

  final OfficialCalendarCacheRepository _officialCache;
  final ShuroiulamoOfficialProvider _officialProvider;
  final PrayerTimesCalculator _calculator;
  final OfficialScheduleBuilder _scheduleBuilder;
  final TajikistanDetector _detector;
  final TajikistanNearestRegionResolver _regionResolver;
  final TajikistanDistancePolicy _distancePolicy;
  final PrayerClock _clock;

  static const _parser = ShuroiulamoResponseParser();
  static const _validator = OfficialCalendarValidator();

  Future<PrayerProviderResult> resolve({
    required PrayerLocation location,
    required PrayerCalculationSettings settings,
    required PrayerTimeAdjustments adjustments,
    required DateTime startDate,
    required int dayCount,
    bool forceOfficialRefresh = false,
  }) async {
    final isTj = _detector.isTajikistan(
      countryName: location.countryName,
      countryCode: location.countryCode,
      timezoneId: location.timezoneId,
      latitude: location.latitude,
      longitude: location.longitude,
    );

    if (!isTj || location.useAstronomicalFallback) {
      return _astronomical(
        location: location,
        settings: settings,
        adjustments: adjustments,
        startDate: startDate,
        dayCount: dayCount,
      );
    }

    final regionMatch = _regionResolver.resolve(
      latitude: location.latitude,
      longitude: location.longitude,
      geocoderCityLabel: location.cityName,
      manualRegionId: location.matchedRegionId,
      autoApplyMaxKm: _distancePolicy.autoApplyMaxKm,
      approximateMaxKm: _distancePolicy.approximateMaxKm,
    );

    if (!regionMatch.canUseOfficialOffset) {
      return _astronomical(
        location: location,
        settings: settings,
        adjustments: adjustments,
        startDate: startDate,
        dayCount: dayCount,
        diagnostics: ['official skipped: region=${regionMatch.region.id}'],
      );
    }

    final diagnostics = <String>[];
    final monthsNeeded = _monthsForRange(startDate, dayCount);
    final calendars = <OfficialMonthCalendar>[];
    var fetchedFromNetwork = false;

    for (final ym in monthsNeeded) {
      final calendar = await _loadMonth(
        ym,
        diagnostics,
        forceRefresh: forceOfficialRefresh,
      );
      if (calendar != null &&
          calendar.validationStatus == OfficialCalendarValidationStatus.valid) {
        calendars.add(calendar);
        if (diagnostics.any((d) => d.contains('saved $ym'))) {
          fetchedFromNetwork = true;
        }
      }
    }

    if (calendars.isNotEmpty) {
      final schedules = <DailyPrayerSchedule>[];
      var officialDayCount = 0;
      var adhanDayCount = 0;

      for (var i = 0; i < dayCount; i++) {
        final date = DateTime(
          startDate.year,
          startDate.month,
          startDate.day + i,
        );
        final ym = '${date.year}-${date.month.toString().padLeft(2, '0')}';
        OfficialMonthCalendar? calendar;
        for (final c in calendars) {
          if (c.yearMonth == ym) {
            calendar = c;
            break;
          }
        }

        DailyPrayerSchedule? day;
        if (calendar != null) {
          day = _scheduleBuilder.buildDay(
            calendar: calendar,
            date: date,
            offsetMinutes: regionMatch.region.offsetMinutes,
            timezoneId: location.timezoneId,
            adjustments: adjustments,
          );
        }

        if (day != null) {
          schedules.add(day);
          officialDayCount++;
        } else {
          schedules.add(
            _calculator.calculateDay(
              location: location,
              settings: settings,
              adjustments: adjustments,
              date: date,
            ),
          );
          adhanDayCount++;
          diagnostics.add('adhan fallback for $ym-${date.day}');
        }
      }

      if (officialDayCount > 0) {
        final todaySchedule = schedules.first;
        final todayUsesOfficial = todaySchedule.usesOfficialSource;
        return PrayerProviderResult(
          schedules: schedules,
          metadata: PrayerScheduleMetadata(
            source:
                fetchedFromNetwork
                    ? PrayerDataSource.officialNetwork
                    : PrayerDataSource.officialCache,
            baseCity: 'Dushanbe',
            regionId: regionMatch.region.id,
            offsetMinutes: regionMatch.region.offsetMinutes,
            matchType: location.matchType ?? regionMatch.matchType,
            distanceKm: location.distanceKm ?? regionMatch.distanceKm,
            fetchedAt: calendars.first.fetchedAt,
            approximateRegion: regionMatch.approximateRegion,
            parserVersion: ShuroiulamoResponseParser.parserVersion,
            checksum: calendars.first.checksum,
            todayUsesOfficial: todayUsesOfficial,
            hasUserAdjustments: adjustments.hasAny && todayUsesOfficial,
            hasMissingOfficialDates: adhanDayCount > 0,
          ),
          diagnostics: diagnostics,
        );
      }
      diagnostics.add('official calendars incomplete for requested range');
    }

    return _astronomical(
      location: location,
      settings: settings,
      adjustments: adjustments,
      startDate: startDate,
      dayCount: dayCount,
      diagnostics: diagnostics,
    );
  }

  Future<OfficialMonthCalendar?> _loadMonth(
    String yearMonth,
    List<String> diagnostics, {
    bool forceRefresh = false,
  }) async {
    final parts = yearMonth.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final now = _clock.nowUtc;

    var calendar = _officialCache.month(yearMonth);
    if (calendar != null &&
        calendar.parserVersion != ShuroiulamoResponseParser.parserVersion) {
      diagnostics.add(
        'stale parser ${calendar.parserVersion} for $yearMonth, refetching',
      );
      calendar = null;
    }
    final fetchState = _officialCache.fetchState;
    final hasValidCache =
        calendar != null &&
        calendar.validationStatus == OfficialCalendarValidationStatus.valid;
    final shouldFetch =
        !_officialProvider.shouldSkipFetch(
          state: fetchState,
          now: now,
          yearMonth: yearMonth,
          hasValidCache: hasValidCache,
          forceRefresh: forceRefresh,
        );

    if (!shouldFetch) {
      diagnostics.add('network skipped (cache policy) for $yearMonth');
    }

    if (shouldFetch) {
      try {
        final body = await _officialProvider.fetchMonthBody(
          year: year,
          month: month,
        );
        final trimmed = body.trim();
        if (trimmed == 'no' || trimmed == 'nono') {
          diagnostics.add('network returned no for $yearMonth');
          await _officialCache.saveFetchState(
            fetchState.copyWith(
              lastAttemptAt: now,
              lastResult: 'no:$yearMonth',
            ),
          );
        } else {
          final parsed = _parser.parseMonth(body);
          final validation = _validator.validate(
            year: year,
            month: month,
            days: parsed,
          );
          if (!validation.isValid) {
            diagnostics.add(
              'validation failed $yearMonth: ${validation.errors.join('; ')}',
            );
            await _officialCache.saveFetchState(
              fetchState.copyWith(
                lastAttemptAt: now,
                lastResult: 'invalid:$yearMonth',
              ),
            );
          } else {
            final built = buildOfficialMonthCalendar(
              year: year,
              month: month,
              parsedDays: parsed,
              validation: validation,
              fetchedAt: now,
              sourceUrl: TajikistanRegionRegistry.sourceUrl,
            );
            final existing = _officialCache.month(yearMonth);
            if (existing == null || existing.checksum != built.checksum) {
              await _officialCache.saveMonth(built);
              diagnostics.add('saved $yearMonth from network');
            } else {
              await _officialCache.saveMonth(existing);
              diagnostics.add('checksum unchanged $yearMonth');
            }
            await _officialCache.saveFetchState(
              fetchState.copyWith(
                lastAttemptAt: now,
                lastSuccessAt: now,
                lastResult: 'ok:$yearMonth',
              ),
            );
            calendar = _officialCache.month(yearMonth);
          }
        }
      } catch (e) {
        diagnostics.add('network error $yearMonth: $e');
        await _officialCache.saveFetchState(
          fetchState.copyWith(
            lastAttemptAt: now,
            lastResult: 'error:$yearMonth',
          ),
        );
      }
    }

    return calendar;
  }

  PrayerProviderResult _astronomical({
    required PrayerLocation location,
    required PrayerCalculationSettings settings,
    required PrayerTimeAdjustments adjustments,
    required DateTime startDate,
    required int dayCount,
    List<String> diagnostics = const [],
  }) {
    final schedules = _calculator.calculateRange(
      location: location,
      settings: settings,
      adjustments: adjustments,
      startDate: startDate,
      dayCount: dayCount,
    );
    return PrayerProviderResult(
      schedules: schedules,
      metadata: PrayerScheduleMetadata(
        source: PrayerDataSource.astronomical,
        hasUserAdjustments: adjustments.hasAny,
      ),
      diagnostics: diagnostics,
    );
  }

  List<String> _monthsForRange(DateTime startDate, int dayCount) {
    final months = <String>{};
    for (var i = 0; i < dayCount; i++) {
      final date = DateTime(startDate.year, startDate.month, startDate.day + i);
      months.add('${date.year}-${date.month.toString().padLeft(2, '0')}');
    }
    return months.toList();
  }
}
