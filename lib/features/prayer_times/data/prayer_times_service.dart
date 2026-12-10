import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_calendar_cache_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/prayer_location_enricher.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/prayer_schedule_orchestrator.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_region_registry.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_geolocation_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_location_factory.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_location_search_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_location_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_notification_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_schedule_metadata_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_settings_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_cache_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_calculator.dart';
import 'package:taqwa_academy/features/prayer_times/debug/prayer_times_debug_log.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_data_source.dart';
import 'package:taqwa_academy/features/prayer_times/domain/location_search_result.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_clock.dart';
import 'package:taqwa_academy/features/prayer_times/domain/current_prayer_state.dart';
import 'package:taqwa_academy/features/prayer_times/domain/daily_prayer_schedule.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_location.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_notification_settings.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_schedule_metadata.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_state_resolver.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_time_adjustments.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/prayer_times_l10n.dart';

typedef PrayerNotificationTextBuilder =
    String Function(PrayerName prayer, {required bool isBody});

class PrayerTimesSnapshot {
  const PrayerTimesSnapshot({
    required this.location,
    required this.today,
    required this.tomorrow,
    required this.settings,
    required this.adjustments,
    required this.notificationSettings,
    required this.currentState,
    required this.lastCalculatedAt,
    this.metadata,
  });

  final PrayerLocation location;
  final DailyPrayerSchedule today;
  final DailyPrayerSchedule tomorrow;
  final PrayerCalculationSettings settings;
  final PrayerTimeAdjustments adjustments;
  final PrayerNotificationSettings notificationSettings;
  final CurrentPrayerState currentState;
  final DateTime lastCalculatedAt;
  final PrayerScheduleMetadata? metadata;
}

class PrayerTimesService extends ChangeNotifier {
  PrayerTimesService({
    required PrayerLocationRepository locationRepository,
    required PrayerSettingsRepository settingsRepository,
    required PrayerTimesCacheRepository cacheRepository,
    required OfficialCalendarCacheRepository officialCacheRepository,
    required PrayerScheduleMetadataRepository metadataRepository,
    required PrayerGeolocationService geolocationService,
    required PrayerNotificationService notificationService,
    PrayerLocationSearchService? locationSearchService,
    PrayerScheduleOrchestrator? orchestrator,
    PrayerLocationEnricher? locationEnricher,
    PrayerTimesCalculator? calculator,
    PrayerStateResolver? stateResolver,
    PrayerClock? clock,
  }) : _locationRepository = locationRepository,
       _settingsRepository = settingsRepository,
       _cacheRepository = cacheRepository,
       _officialCacheRepository = officialCacheRepository,
       _metadataRepository = metadataRepository,
       _geolocationService = geolocationService,
       _notificationService = notificationService,
       _locationSearchService =
           locationSearchService ??
           PrayerLocationSearchService(geolocation: geolocationService),
       _orchestrator =
           orchestrator ??
           PrayerScheduleOrchestrator(officialCache: officialCacheRepository),
       _locationEnricher = locationEnricher ?? const PrayerLocationEnricher(),
       _calculator = calculator ?? const PrayerTimesCalculator(),
       _stateResolver = stateResolver ?? const PrayerStateResolver(),
       _clock = clock ?? const PrayerClock();

  static const cacheDays = 30;
  static const notificationDays = 7;

  Locale _locale = const Locale('tg');
  DateTime? _lastNotificationSyncDate;

  final PrayerLocationRepository _locationRepository;
  final PrayerSettingsRepository _settingsRepository;
  final PrayerTimesCacheRepository _cacheRepository;
  final OfficialCalendarCacheRepository _officialCacheRepository;
  final PrayerScheduleMetadataRepository _metadataRepository;
  final PrayerGeolocationService _geolocationService;
  final PrayerNotificationService _notificationService;
  final PrayerLocationSearchService _locationSearchService;
  final PrayerScheduleOrchestrator _orchestrator;
  final PrayerLocationEnricher _locationEnricher;
  final PrayerTimesCalculator _calculator;
  final PrayerStateResolver _stateResolver;
  final PrayerClock _clock;

  PrayerLocation? get savedLocation => _locationRepository.savedLocation;

  PrayerScheduleMetadata? get scheduleMetadata => _metadataRepository.metadata;

  PrayerCalculationSettings get calculationSettings =>
      _settingsRepository.calculationSettings;

  PrayerTimeAdjustments get adjustments => _settingsRepository.adjustments;

  PrayerNotificationSettings get notificationSettings =>
      _settingsRepository.notificationSettings;

  PrayerGeolocationService get geolocation => _geolocationService;

  PrayerNotificationService get notifications => _notificationService;

  void updateLocale(Locale locale) => _locale = locale;

  Future<void> onAppResume() async {
    final location = savedLocation;
    if (location == null) return;
    final today = _clock.calendarDateInLocation(location.timezoneId);
    if (_lastNotificationSyncDate == null ||
        !_sameDay(_lastNotificationSyncDate!, today)) {
      await refreshSchedules();
      return;
    }
    await ensureNotificationsIfPermitted();
  }

  /// Schedules notifications when OS permission is already granted.
  Future<void> ensureNotificationsIfPermitted() async {
    final location = savedLocation;
    if (location == null || !notificationSettings.masterEnabled) return;
    if (!await _notificationService.hasPermission()) return;
    await _syncNotificationsFromCache(timezoneId: location.timezoneId);
  }

  Future<void> syncNotificationsFromCache() async {
    final location = savedLocation;
    if (location == null) return;
    await _syncNotificationsFromCache(timezoneId: location.timezoneId);
  }

  Future<PrayerGeolocationResult> refreshGpsLocation() =>
      _persistLocationResult(_geolocationService.fetchCurrentLocation());

  Future<PrayerGeolocationResult> setManualCity(String query) =>
      _persistLocationResult(_geolocationService.searchCity(query));

  Future<LocationSearchResponse> searchLocations({
    required String query,
    required String localeCode,
  }) => _locationSearchService.search(query: query, localeCode: localeCode);

  Future<PrayerGeolocationResult> applySearchResult(
    LocationSearchResult result,
  ) async {
    if (result.regionId != null) {
      final region = TajikistanRegionRegistry.byId(result.regionId);
      if (region != null) {
        return applyLocation(
          PrayerLocationFactory.createLocationFromOfficialTajikRegion(region),
        );
      }
    }
    var location = PrayerLocationFactory.createLocationFromGeocodingResult(
      result,
    );
    location = _locationEnricher.enrich(location);
    return applyLocation(location);
  }

  Future<PrayerGeolocationResult> applyLocation(PrayerLocation location) async {
    await _locationRepository.save(location);
    await _refreshSchedulesInternal(resolved: location, notificationText: null);
    return PrayerGeolocationResult.success(location);
  }

  Future<PrayerGeolocationResult> selectOfficialRegion(String regionId) async {
    final region = TajikistanRegionRegistry.byId(regionId);
    if (region == null) {
      return const PrayerGeolocationResult.failure(
        PrayerLocationFailure.cityNotFound,
      );
    }
    return applyLocation(
      PrayerLocationFactory.createLocationFromOfficialTajikRegion(region),
    );
  }

  Future<PrayerGeolocationResult> useSavedLocation() async {
    final saved = savedLocation;
    if (saved == null) {
      return const PrayerGeolocationResult.failure(
        PrayerLocationFailure.cityNotFound,
      );
    }
    await _refreshSchedulesInternal(resolved: saved, notificationText: null);
    return PrayerGeolocationResult.success(saved);
  }

  Future<PrayerGeolocationResult> _persistLocationResult(
    Future<PrayerGeolocationResult> future,
  ) async {
    final result = await future;
    if (result.isSuccess) {
      final enriched = _locationEnricher.enrich(result.location!);
      await _locationRepository.save(enriched);
      await _refreshSchedulesInternal(
        resolved: enriched,
        notificationText: null,
      );
      return PrayerGeolocationResult.success(enriched);
    }
    return result;
  }

  Future<PrayerGeolocationResult> refreshSchedules({
    PrayerLocation? location,
    PrayerNotificationTextBuilder? notificationText,
    bool forceOfficialRefresh = false,
  }) async {
    final resolved = location ?? savedLocation;
    if (resolved == null) {
      return const PrayerGeolocationResult.failure(
        PrayerLocationFailure.cityNotFound,
      );
    }

    await _refreshSchedulesInternal(
      resolved: resolved,
      notificationText: notificationText,
      forceOfficialRefresh: forceOfficialRefresh,
    );
    return PrayerGeolocationResult.success(resolved);
  }

  Future<void> _refreshSchedulesInternal({
    required PrayerLocation resolved,
    PrayerNotificationTextBuilder? notificationText,
    bool forceOfficialRefresh = false,
  }) async {
    final settings = calculationSettings;
    final startDate = _clock.calendarDateInLocation(resolved.timezoneId);

    PrayerTimesDebugLog.section('Schedule refresh');
    PrayerTimesDebugLog.log('City: ${resolved.cityName}');
    PrayerTimesDebugLog.log(
      'Coordinates: ${resolved.latitude.toStringAsFixed(4)}, ${resolved.longitude.toStringAsFixed(4)}',
    );
    PrayerTimesDebugLog.log('Timezone: ${resolved.timezoneId}');
    PrayerTimesDebugLog.log('Region: ${resolved.matchedRegionId ?? 'none'}');

    final result = await _orchestrator.resolve(
      location: resolved,
      settings: settings,
      adjustments: adjustments,
      startDate: startDate,
      dayCount: cacheDays,
      forceOfficialRefresh: forceOfficialRefresh,
    );

    for (final line in result.diagnostics) {
      PrayerTimesDebugLog.log(line);
    }
    _logSourceSummary(result.metadata);

    await _cacheRepository.save(result.schedules);
    await _metadataRepository.save(result.metadata);
    await _officialCacheRepository.pruneOldMonths(now: _clock.nowUtc);
    final now = _clock.nowUtc;
    await _settingsRepository.saveLastCalculatedAt(now);

    await _syncNotifications(
      schedules: result.schedules,
      timezoneId: resolved.timezoneId,
      startDate: startDate,
    );
    notifyListeners();
  }

  void _logSourceSummary(PrayerScheduleMetadata metadata) {
    final official =
        metadata.source == PrayerDataSource.officialNetwork ||
        metadata.source == PrayerDataSource.officialCache;
    PrayerTimesDebugLog.log(
      'Prayer Source: ${official ? 'Official' : 'Astronomical (adhan_dart)'}',
    );
    PrayerTimesDebugLog.log(
      'Official calendar: ${metadata.todayUsesOfficial ? 'Loaded' : 'Unavailable for today'}',
    );
    PrayerTimesDebugLog.log('Fallback: ${official ? 'No' : 'adhan_dart'}');
  }

  Future<void> _syncNotificationsFromCache({required String timezoneId}) async {
    final startDate = _clock.calendarDateInLocation(timezoneId);
    final schedules = <DailyPrayerSchedule>[];
    for (var i = 0; i < notificationDays; i++) {
      final date = DateTime(startDate.year, startDate.month, startDate.day + i);
      final schedule = _cacheRepository.scheduleForDate(date);
      if (schedule != null) schedules.add(schedule);
    }
    await _syncNotifications(
      schedules: schedules,
      timezoneId: timezoneId,
      startDate: startDate,
    );
  }

  Future<void> _syncNotifications({
    required List<DailyPrayerSchedule> schedules,
    required String timezoneId,
    required DateTime startDate,
  }) async {
    final l10n = lookupAppLocalizations(_locale);
    await _notificationService.reschedule(
      schedules: schedules.take(notificationDays).toList(),
      settings: notificationSettings,
      timezoneId: timezoneId,
      notificationTitle: l10n.prayerNotificationTitle,
      bodyForPrayer: l10n.prayerNotificationBody,
      daysAhead: notificationDays,
      metadata: scheduleMetadata,
      rangeStartDate: startDate,
    );
    _lastNotificationSyncDate = startDate;
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> saveCalculationSettings(
    PrayerCalculationSettings settings, {
    PrayerNotificationTextBuilder? notificationText,
  }) async {
    await _settingsRepository.saveCalculationSettings(settings);
    await refreshSchedules(notificationText: notificationText);
  }

  Future<void> saveAdjustments(
    PrayerTimeAdjustments adjustments, {
    PrayerNotificationTextBuilder? notificationText,
  }) async {
    await _settingsRepository.saveAdjustments(adjustments);
    await refreshSchedules(notificationText: notificationText);
  }

  Future<void> saveNotificationSettings(
    PrayerNotificationSettings settings, {
    PrayerNotificationTextBuilder? notificationText,
  }) async {
    await _settingsRepository.saveNotificationSettings(settings);
    await refreshSchedules(notificationText: notificationText);
  }

  Future<void> resetAdjustments({
    PrayerNotificationTextBuilder? notificationText,
  }) async {
    await saveAdjustments(
      const PrayerTimeAdjustments(),
      notificationText: notificationText,
    );
  }

  PrayerTimesSnapshot? snapshot() {
    final location = savedLocation;
    if (location == null) return null;

    final todayDate = _clock.calendarDateInLocation(location.timezoneId);
    var today = _cacheRepository.scheduleForDate(todayDate);
    var tomorrow = _cacheRepository.scheduleForDate(
      todayDate.add(const Duration(days: 1)),
    );

    if (today == null || tomorrow == null) {
      today = _calculator.calculateDay(
        location: location,
        settings: calculationSettings,
        adjustments: adjustments,
        date: todayDate,
      );
      tomorrow = _calculator.calculateDay(
        location: location,
        settings: calculationSettings,
        adjustments: adjustments,
        date: todayDate.add(const Duration(days: 1)),
      );
    }

    final now = _clock.nowInLocation(location.timezoneId);
    final state = _stateResolver.resolve(
      today: today,
      tomorrow: tomorrow,
      now: now,
    );

    return PrayerTimesSnapshot(
      location: location,
      today: today,
      tomorrow: tomorrow,
      settings: calculationSettings,
      adjustments: adjustments,
      notificationSettings: notificationSettings,
      currentState: state,
      lastCalculatedAt:
          _settingsRepository.lastCalculatedAt ?? location.updatedAt,
      metadata: scheduleMetadata,
    );
  }

  bool get isScheduleStale {
    final last = _settingsRepository.lastCalculatedAt;
    if (last == null) return true;
    return DateTime.now().difference(last).inDays >= cacheDays - 3;
  }
}
