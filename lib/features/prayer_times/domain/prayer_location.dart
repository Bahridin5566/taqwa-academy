import 'package:taqwa_academy/features/prayer_times/domain/region_match_type.dart';

enum PrayerLocationSource { gps, manual, cached, officialRegion }

class PrayerLocation {
  const PrayerLocation({
    required this.latitude,
    required this.longitude,
    required this.cityName,
    required this.countryName,
    required this.timezoneId,
    required this.updatedAt,
    required this.source,
    this.countryCode = '',
    this.matchedRegionId,
    this.distanceKm,
    this.matchType,
    this.useAstronomicalFallback = false,
  });

  final double latitude;
  final double longitude;
  final String cityName;
  final String countryName;
  final String countryCode;
  final String timezoneId;
  final DateTime updatedAt;
  final PrayerLocationSource source;
  final String? matchedRegionId;
  final double? distanceKm;
  final RegionMatchType? matchType;
  final bool useAstronomicalFallback;

  String get displayLabel =>
      countryName.isEmpty ? cityName : '$cityName • $countryName';

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'cityName': cityName,
    'countryName': countryName,
    'countryCode': countryCode,
    'timezoneId': timezoneId,
    'updatedAt': updatedAt.toIso8601String(),
    'source': source.name,
    'matchedRegionId': matchedRegionId,
    'distanceKm': distanceKm,
    'matchType': matchType?.name,
    'useAstronomicalFallback': useAstronomicalFallback,
  };

  factory PrayerLocation.fromJson(Map<String, dynamic> json) {
    return PrayerLocation(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      cityName: json['cityName'] as String,
      countryName: json['countryName'] as String? ?? '',
      countryCode: json['countryCode'] as String? ?? '',
      timezoneId: json['timezoneId'] as String,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      source: PrayerLocationSource.values.byName(json['source'] as String),
      matchedRegionId: json['matchedRegionId'] as String?,
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
      matchType:
          json['matchType'] == null
              ? null
              : RegionMatchType.values.byName(json['matchType'] as String),
      useAstronomicalFallback:
          json['useAstronomicalFallback'] as bool? ?? false,
    );
  }

  PrayerLocation copyWith({
    double? latitude,
    double? longitude,
    String? cityName,
    String? countryName,
    String? countryCode,
    String? timezoneId,
    DateTime? updatedAt,
    PrayerLocationSource? source,
    String? matchedRegionId,
    double? distanceKm,
    RegionMatchType? matchType,
    bool? useAstronomicalFallback,
  }) {
    return PrayerLocation(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      cityName: cityName ?? this.cityName,
      countryName: countryName ?? this.countryName,
      countryCode: countryCode ?? this.countryCode,
      timezoneId: timezoneId ?? this.timezoneId,
      updatedAt: updatedAt ?? this.updatedAt,
      source: source ?? this.source,
      matchedRegionId: matchedRegionId ?? this.matchedRegionId,
      distanceKm: distanceKm ?? this.distanceKm,
      matchType: matchType ?? this.matchType,
      useAstronomicalFallback:
          useAstronomicalFallback ?? this.useAstronomicalFallback,
    );
  }
}
