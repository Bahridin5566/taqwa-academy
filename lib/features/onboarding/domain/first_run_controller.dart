import 'package:flutter/material.dart';

import 'package:taqwa_academy/core/l10n/country_language_recommender.dart';
import 'package:taqwa_academy/core/l10n/locale_service.dart';
import 'package:taqwa_academy/core/setup/initial_setup_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_geolocation_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_service.dart';

enum LocationDetectionStatus {
  success,
  permissionDenied,
  permanentlyDenied,
  servicesDisabled,
  unavailable,
}

class LocationDetectionResult {
  const LocationDetectionResult._(this.status, this.countryCode);

  const LocationDetectionResult.success(String? countryCode)
    : this._(LocationDetectionStatus.success, countryCode);

  const LocationDetectionResult.failure(LocationDetectionStatus status)
    : this._(status, null);

  final LocationDetectionStatus status;
  final String? countryCode;

  bool get isSuccess => status == LocationDetectionStatus.success;
}

/// Pure orchestration logic for the non-blocking first-run flow.
///
/// Holds no UI. Never requests OS permissions until [detectLocation] is
/// explicitly called by a user action.
class FirstRunController {
  FirstRunController({
    required PrayerTimesService prayerTimesService,
    required LocaleService localeService,
    required InitialSetupRepository setupRepository,
    CountryLanguageRecommender recommender = const CountryLanguageRecommender(),
  }) : _prayerTimesService = prayerTimesService,
       _localeService = localeService,
       _setupRepository = setupRepository,
       _recommender = recommender;

  final PrayerTimesService _prayerTimesService;
  final LocaleService _localeService;
  final InitialSetupRepository _setupRepository;
  final CountryLanguageRecommender _recommender;

  /// Whether the first-run location prompt should be offered.
  ///
  /// Only for fresh installs without a configured city that have not yet
  /// resolved the prompt. Migrated users (legacy onboarding completed) are
  /// never re-prompted.
  bool shouldOfferLocation() {
    if (_prayerTimesService.savedLocation != null) return false;
    if (_setupRepository.locationPromptResolved) return false;
    if (_setupRepository.isCompleted) return false;
    return true;
  }

  Future<void> markLocationPromptResolved() =>
      _setupRepository.markLocationPromptResolved();

  /// Requests location once, mapping outcomes to a UI-friendly status.
  Future<LocationDetectionResult> detectLocation() async {
    final result = await _prayerTimesService.refreshGpsLocation();
    if (result.isSuccess) {
      return LocationDetectionResult.success(result.location?.countryCode);
    }
    switch (result.failure) {
      case PrayerLocationFailure.permissionDenied:
        final permanentlyDenied =
            await _prayerTimesService.geolocation.isPermissionDeniedForever();
        return LocationDetectionResult.failure(
          permanentlyDenied
              ? LocationDetectionStatus.permanentlyDenied
              : LocationDetectionStatus.permissionDenied,
        );
      case PrayerLocationFailure.locationDisabled:
        return const LocationDetectionResult.failure(
          LocationDetectionStatus.servicesDisabled,
        );
      case PrayerLocationFailure.cityNotFound:
      case PrayerLocationFailure.coordinatesUnavailable:
      case PrayerLocationFailure.timezoneUnavailable:
      case null:
        return const LocationDetectionResult.failure(
          LocationDetectionStatus.unavailable,
        );
    }
  }

  String? get savedCountryCode =>
      _prayerTimesService.savedLocation?.countryCode;

  String? get savedCountryName =>
      _prayerTimesService.savedLocation?.countryName;

  /// Returns the locale to suggest based on a resolved country, or `null` when
  /// nothing should be shown.
  Future<Locale?> languageSuggestion({
    required String? countryCode,
    required Locale currentLocale,
  }) async {
    final userHasDecided = await _localeService.hasUserDecidedLanguage();
    return _recommender.suggestionFor(
      countryCode: countryCode,
      currentLocale: currentLocale,
      userHasDecided: userHasDecided,
    );
  }

  Future<bool> hasUserDecidedLanguage() =>
      _localeService.hasUserDecidedLanguage();

  /// Records that the user declined a language suggestion so it never appears
  /// again and the language is never changed automatically.
  Future<void> declineLanguageSuggestion() =>
      _localeService.markLanguageDecisionMade();

  /// Opens the app settings page so the user can grant a denied permission.
  Future<bool> openAppSettings() =>
      _prayerTimesService.geolocation.openDeviceSettings();

  /// Opens the device location-services settings page so the user can enable
  /// GPS. Distinct from [openAppSettings] (app permission page).
  Future<bool> openLocationServiceSettings() =>
      _prayerTimesService.geolocation.openLocationServiceSettings();
}
