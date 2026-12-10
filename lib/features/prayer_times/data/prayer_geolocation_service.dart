import 'package:geocoding/geocoding.dart';

import 'package:geolocator/geolocator.dart';

import 'package:lat_lng_to_timezone/lat_lng_to_timezone.dart';

import 'package:permission_handler/permission_handler.dart';

import 'package:taqwa_academy/features/prayer_times/debug/prayer_times_debug_log.dart';
import 'package:taqwa_academy/features/prayer_times/domain/location_search_result.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_location.dart';

enum PrayerLocationFailure {
  permissionDenied,

  locationDisabled,

  coordinatesUnavailable,

  cityNotFound,

  timezoneUnavailable,
}

class PrayerGeolocationResult {
  const PrayerGeolocationResult.success(this.location)
    : failure = null,

      message = null;

  const PrayerGeolocationResult.failure(this.failure, {this.message})
    : location = null;

  final PrayerLocation? location;

  final PrayerLocationFailure? failure;

  final String? message;

  bool get isSuccess => location != null;
}

class PrayerGeolocationService {
  Future<bool> isLocationServiceEnabled() =>
      Geolocator.isLocationServiceEnabled();

  Future<bool> hasLocationPermission() async {
    final permission = await Geolocator.checkPermission();

    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  Future<bool> requestLocationPermission() async {
    var permission = await Geolocator.checkPermission();

    PrayerTimesDebugLog.log('Location permission status: $permission');

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      PrayerTimesDebugLog.log('Location permission after request: $permission');
    }

    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  Future<bool> isPermissionDeniedForever() async {
    final permission = await Geolocator.checkPermission();
    return permission == LocationPermission.deniedForever;
  }

  /// Opens the app's system settings page (to grant a denied permission).
  Future<bool> openDeviceSettings() => openAppSettings();

  /// Opens the device location-services settings page (to enable GPS).
  Future<bool> openLocationServiceSettings() =>
      Geolocator.openLocationSettings();

  Future<PrayerGeolocationResult> fetchCurrentLocation() async {
    PrayerTimesDebugLog.section('GPS location');

    final serviceEnabled = await isLocationServiceEnabled();

    PrayerTimesDebugLog.log('Location services enabled: $serviceEnabled');

    if (!serviceEnabled) {
      return const PrayerGeolocationResult.failure(
        PrayerLocationFailure.locationDisabled,
      );
    }

    final granted = await requestLocationPermission();

    if (!granted) {
      PrayerTimesDebugLog.log('Location permission denied');

      return const PrayerGeolocationResult.failure(
        PrayerLocationFailure.permissionDenied,
      );
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,

          timeLimit: Duration(seconds: 20),
        ),
      );

      PrayerTimesDebugLog.log(
        'GPS coordinates: ${position.latitude}, ${position.longitude}',
      );

      return resolveCoordinates(
        latitude: position.latitude,

        longitude: position.longitude,

        source: PrayerLocationSource.gps,
      );
    } catch (error) {
      PrayerTimesDebugLog.log('GPS error: $error');

      return PrayerGeolocationResult.failure(
        PrayerLocationFailure.coordinatesUnavailable,

        message: error.toString(),
      );
    }
  }

  Future<PrayerGeolocationResult> searchCity(String query) async {
    final trimmed = query.trim();

    PrayerTimesDebugLog.section('City search: $trimmed');

    if (trimmed.isEmpty) {
      return const PrayerGeolocationResult.failure(
        PrayerLocationFailure.cityNotFound,
      );
    }

    try {
      final locations = await locationFromAddress(trimmed);

      if (locations.isEmpty) {
        PrayerTimesDebugLog.log('Forward geocoder returned no results');

        return const PrayerGeolocationResult.failure(
          PrayerLocationFailure.cityNotFound,
        );
      }

      final first = locations.first;

      PrayerTimesDebugLog.log(
        'Forward geocoder: ${first.latitude}, ${first.longitude}',
      );

      return resolveCoordinates(
        latitude: first.latitude,

        longitude: first.longitude,

        source: PrayerLocationSource.manual,

        fallbackCityName: trimmed,
      );
    } catch (error) {
      PrayerTimesDebugLog.log('Forward geocoder error: $error');

      return PrayerGeolocationResult.failure(
        PrayerLocationFailure.cityNotFound,

        message: error.toString(),
      );
    }
  }

  Future<List<LocationSearchResult>> searchSuggestions(String query) async {
    PrayerTimesDebugLog.log('Geocoder suggestions: $query');
    try {
      final locations = await locationFromAddress(query);
      final results = <LocationSearchResult>[];
      final seen = <String>{};
      for (final location in locations.take(8)) {
        final resolved = await resolveCoordinates(
          latitude: location.latitude,
          longitude: location.longitude,
          source: PrayerLocationSource.manual,
          fallbackCityName: query,
        );
        if (!resolved.isSuccess) continue;
        final place = resolved.location!;
        final dedupeKey =
            '${place.cityName.toLowerCase()}|${place.countryCode.isNotEmpty ? place.countryCode : place.countryName.toLowerCase()}';
        if (!seen.add(dedupeKey)) continue;
        results.add(
          LocationSearchResult(
            displayCity: place.cityName,
            displayCountry: place.countryName,
            latitude: place.latitude,
            longitude: place.longitude,
            timezoneId: place.timezoneId,
            countryName: place.countryName,
            countryCode: place.countryCode.isEmpty ? null : place.countryCode,
            cityName: place.cityName,
            source: LocationSearchSource.geocoder,
            dedupeKey: dedupeKey,
          ),
        );
      }
      PrayerTimesDebugLog.log('Geocoder suggestions count: ${results.length}');
      return results;
    } catch (error) {
      PrayerTimesDebugLog.log('Geocoder suggestions error: $error');
      rethrow;
    }
  }

  Future<PrayerGeolocationResult> resolveCoordinates({
    required double latitude,

    required double longitude,

    required PrayerLocationSource source,

    String? fallbackCityName,
  }) async {
    final timezoneId = latLngToTimezoneString(latitude, longitude);

    PrayerTimesDebugLog.log('Resolved timezone: $timezoneId');

    if (timezoneId.isEmpty) {
      return const PrayerGeolocationResult.failure(
        PrayerLocationFailure.timezoneUnavailable,
      );
    }

    var cityName = fallbackCityName ?? '';
    var countryName = '';
    var countryCode = '';

    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        cityName =
            place.locality?.isNotEmpty == true
                ? place.locality!
                : place.subAdministrativeArea?.isNotEmpty == true
                ? place.subAdministrativeArea!
                : place.administrativeArea ?? cityName;
        countryName = place.country ?? '';
        countryCode = place.isoCountryCode ?? '';
        PrayerTimesDebugLog.log(
          'Reverse geocoder: city=$cityName country=$countryName code=$countryCode',
        );
      } else {
        PrayerTimesDebugLog.log('Reverse geocoder returned empty list');
      }
    } catch (error) {
      PrayerTimesDebugLog.log('Reverse geocoder error: $error');
    }

    if (cityName.isEmpty) {
      cityName =
          '${latitude.toStringAsFixed(2)}, ${longitude.toStringAsFixed(2)}';

      PrayerTimesDebugLog.log('Using coordinate fallback label: $cityName');
    }

    return PrayerGeolocationResult.success(
      PrayerLocation(
        latitude: latitude,

        longitude: longitude,

        cityName: cityName,
        countryName: countryName,
        countryCode: countryCode,
        timezoneId: timezoneId,

        updatedAt: DateTime.now(),

        source: source,
      ),
    );
  }
}
