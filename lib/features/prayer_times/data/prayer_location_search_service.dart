import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_region_registry.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_geolocation_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_location_display.dart';
import 'package:taqwa_academy/features/prayer_times/domain/location_search_result.dart';
import 'package:taqwa_academy/features/prayer_times/domain/tajikistan_region.dart';

class LocationSearchResponse {
  const LocationSearchResponse({
    required this.results,
    this.geocoderUnavailable = false,
  });

  final List<LocationSearchResult> results;
  final bool geocoderUnavailable;
}

class PrayerLocationSearchService {
  PrayerLocationSearchService({PrayerGeolocationService? geolocation})
    : _geolocation = geolocation ?? PrayerGeolocationService();

  final PrayerGeolocationService _geolocation;

  Future<LocationSearchResponse> search({
    required String query,
    required String localeCode,
  }) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      return const LocationSearchResponse(results: []);
    }

    final local = _searchOfficialRegistry(trimmed, localeCode);
    final results = <LocationSearchResult>[];
    final seen = <String>{};

    void add(LocationSearchResult item) {
      if (seen.add(item.dedupeKey)) results.add(item);
    }

    for (final item in local) {
      add(item);
    }

    var geocoderUnavailable = false;
    try {
      final remote = await _geolocation.searchSuggestions(trimmed);
      for (final item in remote) {
        if (local.any((l) => l.isDuplicateOf(item))) continue;
        add(item);
      }
    } catch (_) {
      geocoderUnavailable = true;
    }

    return LocationSearchResponse(
      results: results,
      geocoderUnavailable: geocoderUnavailable,
    );
  }

  List<LocationSearchResult> _searchOfficialRegistry(
    String query,
    String localeCode,
  ) {
    final normalizedQuery = _normalize(query);
    final matches = <({TajikistanRegion region, int score})>[];

    for (final region in TajikistanRegionRegistry.selectableRegions) {
      final score = _bestMatchScore(region, normalizedQuery);
      if (score == null) continue;
      matches.add((region: region, score: score));
    }

    matches.sort((a, b) => a.score.compareTo(b.score));
    return matches
        .map(
          (entry) => LocationSearchResult(
            displayCity: entry.region.names.forLocale(localeCode),
            displayCountry: PrayerLocationDisplay.canonicalCountryName(
              'Tajikistan',
              localeCode,
            ),
            latitude: entry.region.latitude,
            longitude: entry.region.longitude,
            timezoneId: 'Asia/Dushanbe',
            countryName: 'Tajikistan',
            countryCode: 'TJ',
            regionId: entry.region.id,
            cityName: entry.region.names.en,
            source: LocationSearchSource.officialRegistry,
            dedupeKey: 'tj:${entry.region.id}',
          ),
        )
        .toList();
  }

  int? _bestMatchScore(TajikistanRegion region, String normalizedQuery) {
    var best = 999;
    var found = false;
    for (final label in [
      region.names.tg,
      region.names.ru,
      region.names.en,
      region.names.uz,
      ...region.names.aliases,
    ]) {
      final normalized = _normalize(label);
      if (normalized.startsWith(normalizedQuery)) {
        found = true;
        best = best < normalized.length ? best : normalized.length;
      } else if (normalized.contains(normalizedQuery)) {
        found = true;
        best = best < normalized.length + 100 ? best : normalized.length + 100;
      }
    }
    return found ? best : null;
  }

  static String _normalize(String value) =>
      value.trim().toLowerCase().replaceAll('ё', 'е').replaceAll('ʻ', "'");
}
