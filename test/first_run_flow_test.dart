import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/core/l10n/country_language_recommender.dart';
import 'package:taqwa_academy/core/l10n/locale_service.dart';
import 'package:taqwa_academy/core/l10n/supported_locale_resolver.dart';
import 'package:taqwa_academy/core/setup/initial_setup_bootstrap.dart';
import 'package:taqwa_academy/core/setup/initial_setup_repository.dart';
import 'package:taqwa_academy/features/onboarding/domain/first_run_controller.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_calendar_cache_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_geolocation_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_location_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_notification_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_schedule_metadata_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_settings_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_cache_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_service.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_location.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('CountryLanguageRecommender.recommendedLocale', () {
    const recommender = CountryLanguageRecommender();

    test('TJ maps to tg', () {
      expect(recommender.recommendedLocale('TJ'), const Locale('tg'));
    });

    test('UZ maps to uz', () {
      expect(recommender.recommendedLocale('UZ'), const Locale('uz'));
    });

    test('RU, BY, KZ, KG map to ru', () {
      for (final code in ['RU', 'BY', 'KZ', 'KG']) {
        expect(
          recommender.recommendedLocale(code),
          const Locale('ru'),
          reason: code,
        );
      }
    });

    test('other known countries map to en', () {
      for (final code in ['DE', 'US', 'FR', 'TR']) {
        expect(
          recommender.recommendedLocale(code),
          const Locale('en'),
          reason: code,
        );
      }
    });

    test('is case-insensitive and trims', () {
      expect(recommender.recommendedLocale(' tj '), const Locale('tg'));
    });

    test('null or empty country returns null', () {
      expect(recommender.recommendedLocale(null), isNull);
      expect(recommender.recommendedLocale(''), isNull);
      expect(recommender.recommendedLocale('   '), isNull);
    });
  });

  group('CountryLanguageRecommender.suggestionFor', () {
    const recommender = CountryLanguageRecommender();

    test('no suggestion when the user already decided', () {
      expect(
        recommender.suggestionFor(
          countryCode: 'TJ',
          currentLocale: const Locale('ru'),
          userHasDecided: true,
        ),
        isNull,
      );
    });

    test('no suggestion when recommended equals current language', () {
      expect(
        recommender.suggestionFor(
          countryCode: 'TJ',
          currentLocale: const Locale('tg'),
          userHasDecided: false,
        ),
        isNull,
      );
    });

    test('suggests recommended language when it differs', () {
      expect(
        recommender.suggestionFor(
          countryCode: 'TJ',
          currentLocale: const Locale('ru'),
          userHasDecided: false,
        ),
        const Locale('tg'),
      );
    });

    test('no suggestion for unknown country', () {
      expect(
        recommender.suggestionFor(
          countryCode: null,
          currentLocale: const Locale('ru'),
          userHasDecided: false,
        ),
        isNull,
      );
    });
  });

  group('SupportedLocaleResolver regional codes', () {
    test('ru_RU, en_US, tg_TJ, uz_UZ resolve to base language', () {
      expect(
        SupportedLocaleResolver.fromLanguageCode('ru_RU'),
        const Locale('ru'),
      );
      expect(
        SupportedLocaleResolver.fromLanguageCode('en_US'),
        const Locale('en'),
      );
      expect(
        SupportedLocaleResolver.fromLanguageCode('tg_TJ'),
        const Locale('tg'),
      );
      expect(
        SupportedLocaleResolver.fromLanguageCode('uz_UZ'),
        const Locale('uz'),
      );
    });

    test('unsupported system locale falls back to en', () {
      expect(
        SupportedLocaleResolver.fromLanguageCode('de_DE'),
        const Locale('en'),
      );
      expect(
        SupportedLocaleResolver.fromLanguageCode('fr'),
        const Locale('en'),
      );
    });
  });

  group('LocaleService language decision', () {
    test('fresh install has not decided and has no saved locale', () async {
      final service = LocaleService();
      expect(await service.getSavedLocale(), isNull);
      expect(await service.hasUserDecidedLanguage(), isFalse);
    });

    test('saveLocale persists locale and marks decision', () async {
      final service = LocaleService();
      await service.saveLocale(
        const Locale('ru'),
        source: LocaleSelectionSource.manual,
      );
      expect(await service.getSavedLocale(), const Locale('ru'));
      expect(await service.hasUserDecidedLanguage(), isTrue);
    });

    test(
      'markLanguageDecisionMade records a decision without a locale',
      () async {
        final service = LocaleService();
        await service.markLanguageDecisionMade();
        expect(await service.hasUserDecidedLanguage(), isTrue);
        expect(await service.getSavedLocale(), isNull);
      },
    );

    test(
      'existing saved locale without flag counts as decided (migration)',
      () async {
        SharedPreferences.setMockInitialValues({'app_locale': 'uz'});
        final service = LocaleService();
        expect(await service.hasUserDecidedLanguage(), isTrue);
      },
    );
  });

  group('LocaleService selection source', () {
    test('fresh install reports system source', () async {
      final service = LocaleService();
      expect(await service.getLocaleSource(), LocaleSelectionSource.system);
    });

    test('saveLocale persists the given source', () async {
      final service = LocaleService();
      await service.saveLocale(
        const Locale('tg'),
        source: LocaleSelectionSource.country,
      );
      expect(await service.getLocaleSource(), LocaleSelectionSource.country);
    });

    test('manual selection persists a manual source', () async {
      final service = LocaleService();
      await service.saveLocale(
        const Locale('ru'),
        source: LocaleSelectionSource.manual,
      );
      expect(await service.getLocaleSource(), LocaleSelectionSource.manual);
    });

    test('legacy app_locale without source reads as manual', () async {
      SharedPreferences.setMockInitialValues({'app_locale': 'uz'});
      final service = LocaleService();
      expect(await service.getLocaleSource(), LocaleSelectionSource.manual);
    });

    test('migration stamps legacy app_locale as manual', () async {
      SharedPreferences.setMockInitialValues({'app_locale': 'uz'});
      final service = LocaleService();
      await service.migrateLegacyLocaleSourceIfNeeded();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_locale_source'), 'manual');
      expect(await service.hasUserDecidedLanguage(), isTrue);
    });

    test('country source counts as an explicit decision', () async {
      final service = LocaleService();
      await service.saveLocale(
        const Locale('tg'),
        source: LocaleSelectionSource.country,
      );
      expect(await service.hasUserDecidedLanguage(), isTrue);
    });

    test('system source alone is not an explicit decision', () async {
      final service = LocaleService();
      await service.saveLocale(
        const Locale('en'),
        source: LocaleSelectionSource.system,
      );
      expect(await service.hasUserDecidedLanguage(), isFalse);
    });
  });

  group('InitialSetupBootstrap startup locale priority', () {
    test('manual saved locale has priority over system', () async {
      SharedPreferences.setMockInitialValues({'app_locale': 'ru'});
      final prefs = await SharedPreferences.getInstance();
      final result = await const InitialSetupBootstrap().resolve(
        prefs: prefs,
        localeService: LocaleService(),
        platformLanguageCode: 'en',
      );
      expect(result.locale, const Locale('ru'));
    });

    test(
      'clean install uses supported system locale without saving it',
      () async {
        final prefs = await SharedPreferences.getInstance();
        final localeService = LocaleService();
        final result = await const InitialSetupBootstrap().resolve(
          prefs: prefs,
          localeService: localeService,
          platformLanguageCode: 'ru',
        );
        expect(result.locale, const Locale('ru'));
        expect(await localeService.getSavedLocale(), isNull);
      },
    );

    test(
      'unsupported system locale falls back to en on clean install',
      () async {
        final prefs = await SharedPreferences.getInstance();
        final result = await const InitialSetupBootstrap().resolve(
          prefs: prefs,
          localeService: LocaleService(),
          platformLanguageCode: 'de',
        );
        expect(result.locale, const Locale('en'));
      },
    );

    test(
      'legacy completed setup without app_locale uses system, not tg',
      () async {
        SharedPreferences.setMockInitialValues({
          'initial_setup_completed': true,
        });
        final prefs = await SharedPreferences.getInstance();
        final result = await const InitialSetupBootstrap().resolve(
          prefs: prefs,
          localeService: LocaleService(),
          platformLanguageCode: 'ru',
        );
        expect(result.locale, const Locale('ru'));
        expect(result.locale, isNot(LocaleService.defaultLocale));
      },
    );

    test(
      'legacy completed setup with unsupported system falls back to en',
      () async {
        SharedPreferences.setMockInitialValues({
          'initial_setup_completed': true,
        });
        final prefs = await SharedPreferences.getInstance();
        final result = await const InitialSetupBootstrap().resolve(
          prefs: prefs,
          localeService: LocaleService(),
          platformLanguageCode: 'de',
        );
        expect(result.locale, const Locale('en'));
      },
    );

    test('legacy app_locale is migrated to a manual source', () async {
      SharedPreferences.setMockInitialValues({
        'initial_setup_completed': true,
        'app_locale': 'uz',
      });
      final prefs = await SharedPreferences.getInstance();
      final localeService = LocaleService();
      final result = await const InitialSetupBootstrap().resolve(
        prefs: prefs,
        localeService: localeService,
        platformLanguageCode: 'ru',
      );
      expect(result.locale, const Locale('uz'));
      expect(
        await localeService.getLocaleSource(),
        LocaleSelectionSource.manual,
      );
    });
  });

  group('FirstRunController.shouldOfferLocation', () {
    test('offers on a clean install with no city', () async {
      final prefs = await SharedPreferences.getInstance();
      final controller = _controller(prefs, geolocation: _FakeGeolocation());
      expect(controller.shouldOfferLocation(), isTrue);
    });

    test('does not offer when a city is already saved', () async {
      final prefs = await SharedPreferences.getInstance();
      await PrayerLocationRepository(prefs).save(_location('UZ'));
      final controller = _controller(prefs, geolocation: _FakeGeolocation());
      expect(controller.shouldOfferLocation(), isFalse);
    });

    test('does not offer after the prompt was resolved', () async {
      final prefs = await SharedPreferences.getInstance();
      await InitialSetupRepository(prefs).markLocationPromptResolved();
      final controller = _controller(prefs, geolocation: _FakeGeolocation());
      expect(controller.shouldOfferLocation(), isFalse);
    });

    test('does not offer to migrated users (legacy setup completed)', () async {
      final prefs = await SharedPreferences.getInstance();
      await InitialSetupRepository(prefs).markCompleted();
      final controller = _controller(prefs, geolocation: _FakeGeolocation());
      expect(controller.shouldOfferLocation(), isFalse);
    });
  });

  group('FirstRunController.detectLocation', () {
    test('success returns the resolved country code', () async {
      final prefs = await SharedPreferences.getInstance();
      final controller = _controller(
        prefs,
        geolocation: _FakeGeolocation(
          result: PrayerGeolocationResult.success(_location('TJ')),
        ),
      );
      final result = await controller.detectLocation();
      expect(result.status, LocationDetectionStatus.success);
      expect(result.countryCode, 'TJ');
    });

    test('permission denied is reported without throwing', () async {
      final prefs = await SharedPreferences.getInstance();
      final controller = _controller(
        prefs,
        geolocation: _FakeGeolocation(
          result: const PrayerGeolocationResult.failure(
            PrayerLocationFailure.permissionDenied,
          ),
        ),
      );
      final result = await controller.detectLocation();
      expect(result.status, LocationDetectionStatus.permissionDenied);
    });

    test('permanent denial is detected', () async {
      final prefs = await SharedPreferences.getInstance();
      final controller = _controller(
        prefs,
        geolocation: _FakeGeolocation(
          result: const PrayerGeolocationResult.failure(
            PrayerLocationFailure.permissionDenied,
          ),
          deniedForever: true,
        ),
      );
      final result = await controller.detectLocation();
      expect(result.status, LocationDetectionStatus.permanentlyDenied);
    });

    test('disabled location services are reported', () async {
      final prefs = await SharedPreferences.getInstance();
      final controller = _controller(
        prefs,
        geolocation: _FakeGeolocation(
          result: const PrayerGeolocationResult.failure(
            PrayerLocationFailure.locationDisabled,
          ),
        ),
      );
      final result = await controller.detectLocation();
      expect(result.status, LocationDetectionStatus.servicesDisabled);
    });
  });

  group('FirstRunController.languageSuggestion', () {
    test('suggests country language when the user has not decided', () async {
      final prefs = await SharedPreferences.getInstance();
      final controller = _controller(prefs, geolocation: _FakeGeolocation());
      final suggestion = await controller.languageSuggestion(
        countryCode: 'TJ',
        currentLocale: const Locale('ru'),
      );
      expect(suggestion, const Locale('tg'));
    });

    test('never suggests after a manual language decision', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await LocaleService().saveLocale(
        const Locale('ru'),
        source: LocaleSelectionSource.manual,
      );
      final controller = _controller(prefs, geolocation: _FakeGeolocation());
      final suggestion = await controller.languageSuggestion(
        countryCode: 'TJ',
        currentLocale: const Locale('ru'),
      );
      expect(suggestion, isNull);
    });
  });
}

FirstRunController _controller(
  SharedPreferences prefs, {
  required PrayerGeolocationService geolocation,
}) {
  return FirstRunController(
    prayerTimesService: _GpsOnlyPrayerTimesService(
      locationRepository: PrayerLocationRepository(prefs),
      settingsRepository: PrayerSettingsRepository(prefs),
      cacheRepository: PrayerTimesCacheRepository(prefs),
      officialCacheRepository: OfficialCalendarCacheRepository(prefs),
      metadataRepository: PrayerScheduleMetadataRepository(prefs),
      geolocationService: geolocation,
      notificationService: PrayerNotificationService.forTesting(),
    ),
    localeService: LocaleService(),
    setupRepository: InitialSetupRepository(prefs),
  );
}

PrayerLocation _location(String countryCode) => PrayerLocation(
  latitude: 38.5,
  longitude: 68.7,
  cityName: 'City',
  countryName: 'Country',
  countryCode: countryCode,
  timezoneId: 'Asia/Dushanbe',
  updatedAt: DateTime(2026),
  source: PrayerLocationSource.gps,
);

class _GpsOnlyPrayerTimesService extends PrayerTimesService {
  _GpsOnlyPrayerTimesService({
    required super.locationRepository,
    required super.settingsRepository,
    required super.cacheRepository,
    required super.officialCacheRepository,
    required super.metadataRepository,
    required super.geolocationService,
    required super.notificationService,
  });

  @override
  Future<PrayerGeolocationResult> refreshGpsLocation() =>
      geolocation.fetchCurrentLocation();
}

class _FakeGeolocation extends PrayerGeolocationService {
  _FakeGeolocation({this.result, this.deniedForever = false});

  final PrayerGeolocationResult? result;
  final bool deniedForever;
  int fetchCount = 0;

  @override
  Future<PrayerGeolocationResult> fetchCurrentLocation() async {
    fetchCount++;
    return result ??
        const PrayerGeolocationResult.failure(
          PrayerLocationFailure.permissionDenied,
        );
  }

  @override
  Future<bool> isPermissionDeniedForever() async => deniedForever;
}
