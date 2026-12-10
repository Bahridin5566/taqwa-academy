import 'dart:math' as math;

import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_region_registry.dart';
import 'package:taqwa_academy/features/prayer_times/domain/region_match_type.dart';
import 'package:taqwa_academy/features/prayer_times/domain/tajikistan_region.dart';

class TajikistanRegionMatch {
  const TajikistanRegionMatch({
    required this.region,
    required this.distanceKm,
    required this.matchType,
    required this.approximateRegion,
    required this.requiresConfirmation,
  });

  final TajikistanRegion region;
  final double distanceKm;
  final RegionMatchType matchType;
  final bool approximateRegion;
  final bool requiresConfirmation;

  bool get canUseOfficialOffset =>
      region.isAutoSelectable && !requiresConfirmation;
}

class TajikistanNearestRegionResolver {
  const TajikistanNearestRegionResolver();

  TajikistanRegionMatch? resolveExactLabel(String? cityLabel) {
    if (cityLabel == null || cityLabel.trim().isEmpty) return null;
    final region = TajikistanRegionRegistry.byLabel(cityLabel);
    if (region == null) return null;
    return TajikistanRegionMatch(
      region: region,
      distanceKm: 0,
      matchType: RegionMatchType.exact,
      approximateRegion: false,
      requiresConfirmation: !region.isAutoSelectable,
    );
  }

  TajikistanRegionMatch resolveNearest({
    required double latitude,
    required double longitude,
    required double autoApplyMaxKm,
    required double approximateMaxKm,
  }) {
    TajikistanRegion? nearest;
    var bestDistance = double.infinity;

    for (final region in TajikistanRegionRegistry.selectableRegions) {
      final distance = haversineKm(
        latitude,
        longitude,
        region.latitude,
        region.longitude,
      );
      if (distance < bestDistance) {
        bestDistance = distance;
        nearest = region;
      }
    }

    final region = nearest ?? TajikistanRegionRegistry.dushanbe;
    final requiresConfirmation = bestDistance > approximateMaxKm;
    final approximate =
        bestDistance > autoApplyMaxKm && bestDistance <= approximateMaxKm;

    return TajikistanRegionMatch(
      region: region,
      distanceKm: bestDistance,
      matchType: RegionMatchType.nearest,
      approximateRegion: approximate,
      requiresConfirmation: requiresConfirmation,
    );
  }

  TajikistanRegionMatch resolve({
    required double latitude,
    required double longitude,
    String? geocoderCityLabel,
    String? manualRegionId,
    required double autoApplyMaxKm,
    required double approximateMaxKm,
  }) {
    if (manualRegionId != null) {
      final region = TajikistanRegionRegistry.byId(manualRegionId);
      if (region != null) {
        final distance = haversineKm(
          latitude,
          longitude,
          region.latitude,
          region.longitude,
        );
        return TajikistanRegionMatch(
          region: region,
          distanceKm: distance,
          matchType: RegionMatchType.manual,
          approximateRegion: distance > autoApplyMaxKm,
          requiresConfirmation: !region.isAutoSelectable,
        );
      }
    }

    final exact = resolveExactLabel(geocoderCityLabel);
    if (exact != null && exact.region.isAutoSelectable) {
      final distance = haversineKm(
        latitude,
        longitude,
        exact.region.latitude,
        exact.region.longitude,
      );
      return TajikistanRegionMatch(
        region: exact.region,
        distanceKm: distance,
        matchType: RegionMatchType.exact,
        approximateRegion:
            distance > autoApplyMaxKm && distance <= approximateMaxKm,
        requiresConfirmation: distance > approximateMaxKm,
      );
    }

    return resolveNearest(
      latitude: latitude,
      longitude: longitude,
      autoApplyMaxKm: autoApplyMaxKm,
      approximateMaxKm: approximateMaxKm,
    );
  }

  static double haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _toRadians(double degrees) => degrees * math.pi / 180;
}
