enum LocationSearchSource { officialRegistry, geocoder }

class LocationSearchResult {
  const LocationSearchResult({
    required this.displayCity,
    required this.displayCountry,
    required this.latitude,
    required this.longitude,
    required this.timezoneId,
    required this.countryName,
    required this.source,
    required this.dedupeKey,
    this.countryCode,
    this.regionId,
    this.cityName,
  });

  final String displayCity;
  final String displayCountry;
  final double latitude;
  final double longitude;
  final String timezoneId;
  final String countryName;
  final String? countryCode;
  final String? regionId;
  final String? cityName;
  final LocationSearchSource source;
  final String dedupeKey;

  String resolvedCityName() => cityName ?? displayCity;

  bool isDuplicateOf(LocationSearchResult other) {
    if (regionId != null && other.regionId == regionId) return true;
    return dedupeKey == other.dedupeKey;
  }
}
