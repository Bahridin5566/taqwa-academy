import 'package:taqwa_academy/features/prayer_times/debug/prayer_times_debug_log.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_detector.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_distance_policy.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_nearest_region_resolver.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_region_registry.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_location_factory.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_location.dart';

class PrayerLocationEnricher {
  const PrayerLocationEnricher({
    TajikistanDetector? detector,
    TajikistanNearestRegionResolver? resolver,
    TajikistanDistancePolicy? distancePolicy,
  }) : _detector = detector ?? const TajikistanDetector(),
       _resolver = resolver ?? const TajikistanNearestRegionResolver(),
       _distancePolicy = distancePolicy ?? const TajikistanDistancePolicy();

  final TajikistanDetector _detector;
  final TajikistanNearestRegionResolver _resolver;
  final TajikistanDistancePolicy _distancePolicy;

  PrayerLocation enrich(PrayerLocation location) {
    final isTj = _detector.isTajikistan(
      countryName: location.countryName,
      countryCode: location.countryCode,
      timezoneId: location.timezoneId,
      latitude: location.latitude,
      longitude: location.longitude,
    );
    if (!isTj) {
      PrayerTimesDebugLog.log(
        'Region enricher: non-Tajikistan (${location.countryName})',
      );
      return location;
    }

    PrayerTimesDebugLog.log(
      'Region enricher: Tajikistan coords '
      '${location.latitude.toStringAsFixed(4)}, '
      '${location.longitude.toStringAsFixed(4)}',
    );

    if (location.source == PrayerLocationSource.officialRegion &&
        location.matchedRegionId != null) {
      final region = TajikistanRegionRegistry.byId(location.matchedRegionId);
      if (region != null) {
        return location.copyWith(
          cityName: region.names.en,
          countryName:
              location.countryName.isEmpty
                  ? 'Tajikistan'
                  : location.countryName,
          useAstronomicalFallback: !region.isAutoSelectable,
        );
      }
    }

    final match = _resolver.resolve(
      latitude: location.latitude,
      longitude: location.longitude,
      geocoderCityLabel: location.cityName,
      manualRegionId: null,
      autoApplyMaxKm: _distancePolicy.autoApplyMaxKm,
      approximateMaxKm: _distancePolicy.approximateMaxKm,
    );

    PrayerTimesDebugLog.log(
      'Region enricher: matched ${match.region.id} '
      '(${match.distanceKm.toStringAsFixed(1)} km, ${match.matchType.name})',
    );

    return location.copyWith(
      countryName:
          location.countryName.isEmpty ? 'Tajikistan' : location.countryName,
      matchedRegionId: match.region.id,
      distanceKm: match.distanceKm,
      matchType: match.matchType,
      useAstronomicalFallback: !match.canUseOfficialOffset,
    );
  }

  PrayerLocation withManualRegion({
    required PrayerLocation base,
    required String regionId,
    bool useAstronomical = false,
  }) {
    final region = TajikistanRegionRegistry.byId(regionId);
    if (region == null) return base;
    return PrayerLocationFactory.createLocationFromOfficialTajikRegion(
      region,
    ).copyWith(
      useAstronomicalFallback: useAstronomical || !region.isAutoSelectable,
    );
  }
}
