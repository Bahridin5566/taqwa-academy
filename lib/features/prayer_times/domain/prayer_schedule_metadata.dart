import 'package:taqwa_academy/features/prayer_times/domain/prayer_data_source.dart';
import 'package:taqwa_academy/features/prayer_times/domain/region_match_type.dart';

class PrayerScheduleMetadata {
  const PrayerScheduleMetadata({
    required this.source,
    this.baseCity = 'Dushanbe',
    this.regionId,
    this.offsetMinutes = 0,
    this.matchType,
    this.distanceKm,
    this.fetchedAt,
    this.stale = false,
    this.approximateRegion = false,
    this.parserVersion,
    this.checksum,
    this.todayUsesOfficial = false,
    this.hasUserAdjustments = false,
    this.hasMissingOfficialDates = false,
  });

  final PrayerDataSource source;
  final String baseCity;
  final String? regionId;
  final int offsetMinutes;
  final RegionMatchType? matchType;
  final double? distanceKm;
  final DateTime? fetchedAt;
  final bool stale;
  final bool approximateRegion;
  final String? parserVersion;
  final String? checksum;
  final bool todayUsesOfficial;
  final bool hasUserAdjustments;
  final bool hasMissingOfficialDates;

  Map<String, dynamic> toJson() => {
    'source': source.name,
    'baseCity': baseCity,
    'regionId': regionId,
    'offsetMinutes': offsetMinutes,
    'matchType': matchType?.name,
    'distanceKm': distanceKm,
    'fetchedAt': fetchedAt?.toUtc().toIso8601String(),
    'stale': stale,
    'approximateRegion': approximateRegion,
    'parserVersion': parserVersion,
    'checksum': checksum,
    'todayUsesOfficial': todayUsesOfficial,
    'hasUserAdjustments': hasUserAdjustments,
    'hasMissingOfficialDates': hasMissingOfficialDates,
  };

  factory PrayerScheduleMetadata.fromJson(Map<String, dynamic> json) {
    return PrayerScheduleMetadata(
      source: PrayerDataSource.values.byName(json['source'] as String),
      baseCity: json['baseCity'] as String? ?? 'Dushanbe',
      regionId: json['regionId'] as String?,
      offsetMinutes: json['offsetMinutes'] as int? ?? 0,
      matchType:
          json['matchType'] == null
              ? null
              : RegionMatchType.values.byName(json['matchType'] as String),
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
      fetchedAt:
          json['fetchedAt'] == null
              ? null
              : DateTime.parse(json['fetchedAt'] as String),
      stale: json['stale'] as bool? ?? false,
      approximateRegion: json['approximateRegion'] as bool? ?? false,
      parserVersion: json['parserVersion'] as String?,
      checksum: json['checksum'] as String?,
      todayUsesOfficial: json['todayUsesOfficial'] as bool? ?? false,
      hasUserAdjustments: json['hasUserAdjustments'] as bool? ?? false,
      hasMissingOfficialDates:
          json['hasMissingOfficialDates'] as bool? ?? false,
    );
  }

  PrayerScheduleMetadata copyWith({
    PrayerDataSource? source,
    String? baseCity,
    String? regionId,
    int? offsetMinutes,
    RegionMatchType? matchType,
    double? distanceKm,
    DateTime? fetchedAt,
    bool? stale,
    bool? approximateRegion,
    String? parserVersion,
    String? checksum,
    bool? todayUsesOfficial,
    bool? hasUserAdjustments,
    bool? hasMissingOfficialDates,
  }) {
    return PrayerScheduleMetadata(
      source: source ?? this.source,
      baseCity: baseCity ?? this.baseCity,
      regionId: regionId ?? this.regionId,
      offsetMinutes: offsetMinutes ?? this.offsetMinutes,
      matchType: matchType ?? this.matchType,
      distanceKm: distanceKm ?? this.distanceKm,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      stale: stale ?? this.stale,
      approximateRegion: approximateRegion ?? this.approximateRegion,
      parserVersion: parserVersion ?? this.parserVersion,
      checksum: checksum ?? this.checksum,
      todayUsesOfficial: todayUsesOfficial ?? this.todayUsesOfficial,
      hasUserAdjustments: hasUserAdjustments ?? this.hasUserAdjustments,
      hasMissingOfficialDates:
          hasMissingOfficialDates ?? this.hasMissingOfficialDates,
    );
  }
}
