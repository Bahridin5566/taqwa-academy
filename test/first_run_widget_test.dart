import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/core/l10n/fallback_localizations.dart';
import 'package:taqwa_academy/core/l10n/locale_service.dart';
import 'package:taqwa_academy/core/setup/initial_setup_repository.dart';
import 'package:taqwa_academy/features/home/presentation/widgets/home_compact_prayer_card.dart';
import 'package:taqwa_academy/features/onboarding/domain/first_run_controller.dart';
import 'package:taqwa_academy/features/onboarding/presentation/first_run_gate.dart';
import 'package:taqwa_academy/features/onboarding/presentation/language_suggestion_dialog.dart';
import 'package:taqwa_academy/features/onboarding/presentation/location_prompt_sheet.dart';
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

  // Bounded pump: the first-run flow completes across a few async gaps.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  Widget wrap(Widget child, {Locale locale = const Locale('en')}) {
    return MaterialApp(
      locale: locale,
      supportedLocales: LocaleService.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        FallbackMaterialLocalizationsDelegate(),
        FallbackWidgetsLocalizationsDelegate(),
        FallbackCupertinoLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: child,
    );
  }

  PrayerTimesService gpsService(
    SharedPreferences prefs,
    _FakeGeolocation geolocation,
  ) {
    return _GpsOnlyPrayerTimesService(
      locationRepository: PrayerLocationRepository(prefs),
      settingsRepository: PrayerSettingsRepository(prefs),
      cacheRepository: PrayerTimesCacheRepository(prefs),
      officialCacheRepository: OfficialCalendarCacheRepository(prefs),
      metadataRepository: PrayerScheduleMetadataRepository(prefs),
      geolocationService: geolocation,
      notificationService: PrayerNotificationService.forTesting(),
    );
  }

  FirstRunController controllerFor(
    SharedPreferences prefs,
    PrayerTimesService service,
  ) {
    return FirstRunController(
      prayerTimesService: service,
      localeService: LocaleService(),
      setupRepository: InitialSetupRepository(prefs),
    );
  }

  Widget gate({
    required FirstRunController controller,
    LocaleChangeCallback? onLocaleChanged,
    Future<bool> Function(BuildContext)? openManualLocation,
    Future<LocationPromptChoice?> Function(BuildContext)? locationPromptFlow,
    Future<bool?> Function(BuildContext, Locale, String)?
    languageSuggestionFlow,
  }) {
    return FirstRunGate(
      controller: controller,
      currentLocale: const Locale('en'),
      onLocaleChanged: onLocaleChanged ?? (_, _) async {},
      openManualLocation: openManualLocation ?? (_) async => false,
      locationPromptFlow: locationPromptFlow,
      languageSuggestionFlow: languageSuggestionFlow,
      child: const Scaffold(body: Text('HOME')),
    );
  }

  group('location prompt sheet', () {
    testWidgets('returns the chosen action', (tester) async {
      LocationPromptChoice? choice;
      await tester.pumpWidget(
        wrap(
          Builder(
            builder:
                (context) => Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () async {
                        choice = await showLocationPromptSheet(context);
                      },
                      child: const Text('open'),
                    ),
                  ),
                ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Detect location'), findsOneWidget);
      expect(find.text('Choose city manually'), findsOneWidget);
      expect(find.text('Later'), findsOneWidget);

      await tester.tap(find.text('Later'));
      await tester.pumpAndSettle();
      expect(choice, LocationPromptChoice.later);
    });
  });

  group('language suggestion dialog', () {
    testWidgets('keep returns false, switch returns true', (tester) async {
      bool? accepted;
      await tester.pumpWidget(
        wrap(
          Builder(
            builder:
                (context) => Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () async {
                        accepted = await showLanguageSuggestionDialog(
                          context,
                          targetLocale: const Locale('tg'),
                          countryName: 'Tajikistan',
                        );
                      },
                      child: const Text('open'),
                    ),
                  ),
                ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Tajikistan'), findsOneWidget);
      expect(find.text('Keep current language'), findsOneWidget);

      await tester.tap(find.text('Keep current language'));
      await tester.pumpAndSettle();
      expect(accepted, isFalse);

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Switch to'));
      await tester.pumpAndSettle();
      expect(accepted, isTrue);
    });
  });

  group('FirstRunGate', () {
    testWidgets(
      'clean install offers the prompt; Later resolves it without requesting permission',
      (tester) async {
        final prefs = await SharedPreferences.getInstance();
        final geolocation = _FakeGeolocation();
        final controller = controllerFor(prefs, gpsService(prefs, geolocation));

        var promptShown = false;
        await tester.pumpWidget(
          wrap(
            gate(
              controller: controller,
              locationPromptFlow: (_) async {
                promptShown = true;
                return LocationPromptChoice.later;
              },
            ),
          ),
        );
        // Home is visible immediately, without blocking.
        expect(find.text('HOME'), findsOneWidget);

        await settle(tester);

        expect(promptShown, isTrue);
        // No OS permission request for the prompt or the "Later" choice.
        expect(geolocation.fetchCount, 0);
        expect(find.text('HOME'), findsOneWidget);
        expect(InitialSetupRepository(prefs).locationPromptResolved, isTrue);
      },
    );

    testWidgets('real sheet appears on a clean install', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final geolocation = _FakeGeolocation();
      final controller = controllerFor(prefs, gpsService(prefs, geolocation));

      await tester.pumpWidget(wrap(gate(controller: controller)));
      await tester.pumpAndSettle();

      expect(find.text('Detect location'), findsOneWidget);
      expect(geolocation.fetchCount, 0);

      await tester.tap(find.text('Later'));
      await tester.pumpAndSettle();
      expect(find.text('Detect location'), findsNothing);
    });

    testWidgets('does not show sheet when a city is already saved', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      await PrayerLocationRepository(prefs).save(_location('UZ'));
      final geolocation = _FakeGeolocation();
      final controller = controllerFor(prefs, gpsService(prefs, geolocation));

      var promptShown = false;
      await tester.pumpWidget(
        wrap(
          gate(
            controller: controller,
            locationPromptFlow: (_) async {
              promptShown = true;
              return LocationPromptChoice.later;
            },
          ),
        ),
      );
      await settle(tester);

      expect(promptShown, isFalse);
      expect(find.text('HOME'), findsOneWidget);
    });

    testWidgets('runs the prompt flow only once even across rebuilds', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      final geolocation = _FakeGeolocation();
      final controller = controllerFor(prefs, gpsService(prefs, geolocation));

      var promptCount = 0;
      Widget buildGate() => gate(
        controller: controller,
        locationPromptFlow: (_) async {
          promptCount++;
          return LocationPromptChoice.later;
        },
      );

      await tester.pumpWidget(wrap(buildGate()));
      await settle(tester);
      await tester.pumpWidget(wrap(buildGate()));
      await tester.pump();
      await tester.pumpWidget(wrap(buildGate()));
      await settle(tester);

      expect(promptCount, 1);
      expect(find.text('HOME'), findsOneWidget);
    });

    testWidgets('permission is requested only after choosing detect', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      final geolocation = _FakeGeolocation(
        result: PrayerGeolocationResult.success(_location('UZ')),
      );
      final controller = controllerFor(prefs, gpsService(prefs, geolocation));

      await tester.pumpWidget(
        wrap(
          gate(
            controller: controller,
            locationPromptFlow: (_) async {
              // Before choosing "detect", no permission was requested.
              expect(geolocation.fetchCount, 0);
              return LocationPromptChoice.detect;
            },
            languageSuggestionFlow: (_, _, _) async => false,
          ),
        ),
      );
      await settle(tester);

      // Permission requested exactly once, and only after choosing detect.
      expect(geolocation.fetchCount, 1);
      expect(find.text('HOME'), findsOneWidget);
    });

    testWidgets('accepting a language suggestion changes the locale', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      final geolocation = _FakeGeolocation(
        result: PrayerGeolocationResult.success(_location('TJ')),
      );
      final controller = controllerFor(prefs, gpsService(prefs, geolocation));

      Locale? changedTo;
      LocaleSelectionSource? changedSource;
      await tester.pumpWidget(
        wrap(
          gate(
            controller: controller,
            onLocaleChanged: (locale, source) async {
              changedTo = locale;
              changedSource = source;
            },
            locationPromptFlow: (_) async => LocationPromptChoice.detect,
            languageSuggestionFlow: (_, target, _) async => true,
          ),
        ),
      );
      await settle(tester);

      expect(changedTo, const Locale('tg'));
      // Confirming a country suggestion is recorded with the country source.
      expect(changedSource, LocaleSelectionSource.country);
    });

    testWidgets('declining a language suggestion records the decision', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      final geolocation = _FakeGeolocation(
        result: PrayerGeolocationResult.success(_location('TJ')),
      );
      final controller = controllerFor(prefs, gpsService(prefs, geolocation));

      await tester.pumpWidget(
        wrap(
          gate(
            controller: controller,
            locationPromptFlow: (_) async => LocationPromptChoice.detect,
            languageSuggestionFlow: (_, _, _) async => false,
          ),
        ),
      );
      await settle(tester);

      expect(await LocaleService().hasUserDecidedLanguage(), isTrue);
    });

    testWidgets(
      'permanentlyDenied: manual button opens picker and suggests language',
      (tester) async {
        final prefs = await SharedPreferences.getInstance();
        final geolocation = _FakeGeolocation(
          result: const PrayerGeolocationResult.failure(
            PrayerLocationFailure.permissionDenied,
          ),
          deniedForever: true,
        );
        final controller = controllerFor(prefs, gpsService(prefs, geolocation));

        var manualOpened = false;
        Locale? suggested;
        await tester.pumpWidget(
          wrap(
            gate(
              controller: controller,
              locationPromptFlow: (_) async => LocationPromptChoice.detect,
              openManualLocation: (_) async {
                manualOpened = true;
                await PrayerLocationRepository(prefs).save(_location('TJ'));
                return true;
              },
              languageSuggestionFlow: (_, target, _) async {
                suggested = target;
                return false;
              },
            ),
          ),
        );
        await settle(tester);

        expect(find.text('Choose city manually'), findsOneWidget);
        await tester.tap(find.text('Choose city manually'));
        await settle(tester);

        expect(manualOpened, isTrue);
        expect(suggested, const Locale('tg'));
      },
    );

    testWidgets('permanentlyDenied: open settings is invoked exactly once', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      final geolocation = _FakeGeolocation(
        result: const PrayerGeolocationResult.failure(
          PrayerLocationFailure.permissionDenied,
        ),
        deniedForever: true,
      );
      final controller = controllerFor(prefs, gpsService(prefs, geolocation));

      await tester.pumpWidget(
        wrap(
          gate(
            controller: controller,
            locationPromptFlow: (_) async => LocationPromptChoice.detect,
          ),
        ),
      );
      await settle(tester);

      expect(find.text('Open settings'), findsOneWidget);
      await tester.tap(find.text('Open settings'));
      await settle(tester);

      expect(geolocation.appSettingsCount, 1);
      expect(geolocation.locationServiceSettingsCount, 0);
      // The permission was requested once (initial detect); no auto re-request.
      expect(geolocation.fetchCount, 1);
    });

    testWidgets('servicesDisabled: enable opens location-service settings', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      final geolocation = _FakeGeolocation(
        result: const PrayerGeolocationResult.failure(
          PrayerLocationFailure.locationDisabled,
        ),
      );
      final controller = controllerFor(prefs, gpsService(prefs, geolocation));

      await tester.pumpWidget(
        wrap(
          gate(
            controller: controller,
            locationPromptFlow: (_) async => LocationPromptChoice.detect,
          ),
        ),
      );
      await settle(tester);

      expect(find.text('Enable location'), findsOneWidget);
      await tester.tap(find.text('Enable location'));
      await settle(tester);

      expect(geolocation.locationServiceSettingsCount, 1);
      expect(geolocation.appSettingsCount, 0);
    });

    testWidgets('servicesDisabled: manual selection works', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final geolocation = _FakeGeolocation(
        result: const PrayerGeolocationResult.failure(
          PrayerLocationFailure.locationDisabled,
        ),
      );
      final controller = controllerFor(prefs, gpsService(prefs, geolocation));

      var manualOpened = false;
      Locale? suggested;
      await tester.pumpWidget(
        wrap(
          gate(
            controller: controller,
            locationPromptFlow: (_) async => LocationPromptChoice.detect,
            openManualLocation: (_) async {
              manualOpened = true;
              await PrayerLocationRepository(prefs).save(_location('TJ'));
              return true;
            },
            languageSuggestionFlow: (_, target, _) async {
              suggested = target;
              return false;
            },
          ),
        ),
      );
      await settle(tester);

      expect(find.text('Choose city manually'), findsOneWidget);
      await tester.tap(find.text('Choose city manually'));
      await settle(tester);

      expect(manualOpened, isTrue);
      expect(suggested, const Locale('tg'));
    });

    testWidgets('permissionDenied: snackbar action opens manual picker', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      final geolocation = _FakeGeolocation(
        result: const PrayerGeolocationResult.failure(
          PrayerLocationFailure.permissionDenied,
        ),
      );
      final controller = controllerFor(prefs, gpsService(prefs, geolocation));

      var manualOpened = false;
      Locale? suggested;
      await tester.pumpWidget(
        wrap(
          gate(
            controller: controller,
            locationPromptFlow: (_) async => LocationPromptChoice.detect,
            openManualLocation: (_) async {
              manualOpened = true;
              await PrayerLocationRepository(prefs).save(_location('TJ'));
              return true;
            },
            languageSuggestionFlow: (_, target, _) async {
              suggested = target;
              return false;
            },
          ),
        ),
      );
      await settle(tester);

      expect(find.text('Choose city manually'), findsOneWidget);
      await tester.tap(find.text('Choose city manually'));
      await settle(tester);

      expect(manualOpened, isTrue);
      expect(suggested, const Locale('tg'));
    });

    testWidgets(
      'language change is awaited before the success message is shown',
      (tester) async {
        final prefs = await SharedPreferences.getInstance();
        final geolocation = _FakeGeolocation(
          result: PrayerGeolocationResult.success(_location('TJ')),
        );
        final controller = controllerFor(prefs, gpsService(prefs, geolocation));

        final completer = Completer<void>();
        await tester.pumpWidget(
          wrap(
            gate(
              controller: controller,
              onLocaleChanged: (locale, source) => completer.future,
              locationPromptFlow: (_) async => LocationPromptChoice.detect,
              languageSuggestionFlow: (_, _, _) async => true,
            ),
          ),
        );
        await settle(tester);

        // The language change is still in flight; no success snackbar yet.
        expect(find.byType(SnackBar), findsNothing);

        completer.complete();
        await settle(tester);

        expect(find.byType(SnackBar), findsOneWidget);
      },
    );

    testWidgets('unavailable: snackbar action opens manual picker', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      final geolocation = _FakeGeolocation(
        result: const PrayerGeolocationResult.failure(
          PrayerLocationFailure.coordinatesUnavailable,
        ),
      );
      final controller = controllerFor(prefs, gpsService(prefs, geolocation));

      var manualOpened = false;
      Locale? suggested;
      await tester.pumpWidget(
        wrap(
          gate(
            controller: controller,
            locationPromptFlow: (_) async => LocationPromptChoice.detect,
            openManualLocation: (_) async {
              manualOpened = true;
              await PrayerLocationRepository(prefs).save(_location('TJ'));
              return true;
            },
            languageSuggestionFlow: (_, target, _) async {
              suggested = target;
              return false;
            },
          ),
        ),
      );
      await settle(tester);

      expect(find.text('Choose city manually'), findsOneWidget);
      await tester.tap(find.text('Choose city manually'));
      await settle(tester);

      expect(manualOpened, isTrue);
      expect(suggested, const Locale('tg'));
    });

    testWidgets(
      'confirming a country suggestion persists locale, source and decision',
      (tester) async {
        final prefs = await SharedPreferences.getInstance();
        final geolocation = _FakeGeolocation(
          result: PrayerGeolocationResult.success(_location('TJ')),
        );
        final controller = controllerFor(prefs, gpsService(prefs, geolocation));
        final localeService = LocaleService();

        await tester.pumpWidget(
          wrap(
            gate(
              controller: controller,
              onLocaleChanged:
                  (locale, source) =>
                      localeService.saveLocale(locale, source: source),
              locationPromptFlow: (_) async => LocationPromptChoice.detect,
              languageSuggestionFlow: (_, _, _) async => true,
            ),
          ),
        );
        await settle(tester);

        expect(prefs.getString('app_locale'), 'tg');
        expect(prefs.getString('app_locale_source'), 'country');
        expect(prefs.getBool('language_decision_made'), isTrue);
      },
    );

    testWidgets('a failing language change does not show the success message', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      final geolocation = _FakeGeolocation(
        result: PrayerGeolocationResult.success(_location('TJ')),
      );
      final controller = controllerFor(prefs, gpsService(prefs, geolocation));

      await tester.pumpWidget(
        wrap(
          gate(
            controller: controller,
            onLocaleChanged: (_, _) async => throw Exception('save failed'),
            locationPromptFlow: (_) async => LocationPromptChoice.detect,
            languageSuggestionFlow: (_, _, _) async => true,
          ),
        ),
      );
      await settle(tester);

      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('prayer card without location', () {
    testWidgets('shows setup state and triggers configure action', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      final service = gpsService(prefs, _FakeGeolocation());
      var setupTapped = false;

      await tester.pumpWidget(
        wrap(
          Builder(
            builder:
                (context) => Scaffold(
                  body: HomeCompactPrayerCard(
                    service: service,
                    l10n: AppLocalizations.of(context)!,
                    onSetupLocation: () => setupTapped = true,
                  ),
                ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Choose city'), findsOneWidget);
      await tester.tap(find.text('Choose city'));
      expect(setupTapped, isTrue);
    });
  });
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
  int appSettingsCount = 0;
  int locationServiceSettingsCount = 0;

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

  @override
  Future<bool> openDeviceSettings() async {
    appSettingsCount++;
    return true;
  }

  @override
  Future<bool> openLocationServiceSettings() async {
    locationServiceSettingsCount++;
    return true;
  }
}
