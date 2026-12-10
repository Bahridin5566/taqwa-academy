import 'package:taqwa_academy/features/prayer_times/domain/location_search_result.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_location.dart';
import 'package:taqwa_academy/features/prayer_times/domain/region_match_type.dart';
import 'package:taqwa_academy/features/prayer_times/domain/tajikistan_region.dart';

class PrayerLocationFactory {
  const PrayerLocationFactory._();

  static const canonicalTajikistanCountry = 'Tajikistan';
  static const tajikistanCountryCode = 'TJ';
  static const tajikistanTimezone = 'Asia/Dushanbe';

  static PrayerLocation createLocationFromOfficialTajikRegion(
    TajikistanRegion region, {
    DateTime? updatedAt,
  }) {
    final now = updatedAt ?? DateTime.now().toUtc();
    return PrayerLocation(
      latitude: region.latitude,
      longitude: region.longitude,
      cityName: region.names.en,
      countryName: canonicalTajikistanCountry,
      countryCode: tajikistanCountryCode,
      timezoneId: tajikistanTimezone,
      updatedAt: now,
      source: PrayerLocationSource.manual,
      matchedRegionId: region.id,
      distanceKm: 0,
      matchType: RegionMatchType.manual,
      useAstronomicalFallback: !region.isAutoSelectable,
    );
  }

  static PrayerLocation createLocationFromGeocodingResult(
    LocationSearchResult result, {
    DateTime? updatedAt,
    PrayerLocationSource source = PrayerLocationSource.manual,
  }) {
    final now = updatedAt ?? DateTime.now().toUtc();
    return PrayerLocation(
      latitude: result.latitude,
      longitude: result.longitude,
      cityName: result.resolvedCityName(),
      countryName: result.countryName,
      countryCode: result.countryCode ?? '',
      timezoneId: result.timezoneId,
      updatedAt: now,
      source: source,
      matchedRegionId: null,
      distanceKm: null,
      matchType: null,
      useAstronomicalFallback: false,
    );
  }
}
