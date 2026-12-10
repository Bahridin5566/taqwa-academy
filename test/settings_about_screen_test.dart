import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/l10n/fallback_localizations.dart';
import 'package:taqwa_academy/core/l10n/locale_service.dart';
import 'package:taqwa_academy/core/setup/initial_setup_repository.dart';
import 'package:taqwa_academy/features/duas/data/dua_favorites_repository.dart';
import 'package:taqwa_academy/features/development/data/development_goal_repository.dart';
import 'package:taqwa_academy/features/development/data/development_path_repository.dart';
import 'package:taqwa_academy/features/development/data/development_path_service.dart';
import 'package:taqwa_academy/features/development/data/topics_catalog_service.dart';
import 'package:taqwa_academy/features/development/data/self_reflection_repository.dart';
import 'package:taqwa_academy/features/development/data/topic_study_repository.dart';
import 'package:taqwa_academy/features/journal/data/heart_journal_repository.dart';
import 'package:taqwa_academy/features/journal/data/heart_journal_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_calendar_cache_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_geolocation_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_location_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_notification_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_schedule_metadata_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_settings_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_cache_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_service.dart';
import 'package:taqwa_academy/features/settings/presentation/screens/about_screen.dart';
import 'package:taqwa_academy/features/settings/presentation/screens/settings_screen.dart';
import 'package:taqwa_academy/shared/data/learning_progress_repository.dart';
import 'package:taqwa_academy/shared/data/notes_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDependencies appDeps;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final goalRepository = DevelopmentGoalRepository(prefs);
    final pathRepository = DevelopmentPathRepository(prefs);
    final topicsCatalog = TopicsCatalogService(locale: const Locale('ru'));
    await topicsCatalog.ensureLoaded();
    final notesRepository = NotesRepository();
    final selfReflectionRepository = SelfReflectionRepository(prefs);
    final heartJournalRepository = HeartJournalRepository.inMemory();
    appDeps = AppDependencies(
      localeService: LocaleService(),
      notesRepository: notesRepository,
      progressRepository: LearningProgressRepository(),
      developmentGoalRepository: goalRepository,
      developmentPathRepository: pathRepository,
      developmentPathService: DevelopmentPathService(
        goalRepository: goalRepository,
        pathRepository: pathRepository,
      ),
      selfReflectionRepository: selfReflectionRepository,
      heartJournalRepository: heartJournalRepository,
      heartJournalService: HeartJournalService(
        heartJournalRepository: heartJournalRepository,
        selfReflectionRepository: selfReflectionRepository,
        notesRepository: notesRepository,
        topicsCatalogService: topicsCatalog,
      ),
      developmentPracticeRepository: DevelopmentPracticeRepository(),
      topicStudyRepository: TopicStudyRepository(prefs),
      topicsCatalogService: topicsCatalog,
      prayerTimesService: PrayerTimesService(
        locationRepository: PrayerLocationRepository(prefs),
        settingsRepository: PrayerSettingsRepository(prefs),
        cacheRepository: PrayerTimesCacheRepository(prefs),
        officialCacheRepository: OfficialCalendarCacheRepository(prefs),
        metadataRepository: PrayerScheduleMetadataRepository(prefs),
        geolocationService: PrayerGeolocationService(),
        notificationService: PrayerNotificationService.forTesting(),
      )..updateLocale(const Locale('ru')),
      duaFavoritesRepository: DuaFavoritesRepository(prefs),
      initialSetupRepository: InitialSetupRepository(prefs),
      initialSetupCompleted: true,
      locale: const Locale('ru'),
    );
  });

  Widget wrap(Widget child, {Locale locale = const Locale('ru')}) {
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

  testWidgets('settings shows About entry without scrolling', (tester) async {
    await tester.pumpWidget(
      wrap(SettingsScreen(deps: appDeps, onLocaleChanged: (_, _) async {})),
    );
    await tester.pump();

    expect(find.text('О приложении'), findsNWidgets(2));
    expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
  });

  testWidgets('About entry opens AboutScreen', (tester) async {
    await tester.pumpWidget(
      wrap(SettingsScreen(deps: appDeps, onLocaleChanged: (_, _) async {})),
    );
    await tester.pump();

    await tester.tap(find.byIcon(Icons.info_outline_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(AboutScreen), findsOneWidget);
  });

  testWidgets('language change blocks re-taps until it completes', (
    tester,
  ) async {
    final completer = Completer<void>();
    var callCount = 0;
    await tester.pumpWidget(
      wrap(
        SettingsScreen(
          deps: appDeps,
          onLocaleChanged: (locale, source) {
            callCount++;
            return completer.future;
          },
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('English'));
    await tester.pump();
    expect(callCount, 1);

    // A second tap while the change is in flight is ignored (no parallel op).
    await tester.tap(find.text('English'));
    await tester.pump();
    expect(callCount, 1);

    completer.complete();
    await tester.pumpAndSettle();

    // Once finished, language selection is available again.
    await tester.tap(find.text('English'));
    await tester.pump();
    expect(callCount, 2);
  });

  testWidgets('SettingsScreen reports the manual selection source', (
    tester,
  ) async {
    Locale? locale;
    LocaleSelectionSource? source;
    await tester.pumpWidget(
      wrap(
        SettingsScreen(
          deps: appDeps,
          onLocaleChanged: (l, s) async {
            locale = l;
            source = s;
          },
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(locale, const Locale('en'));
    expect(source, LocaleSelectionSource.manual);
  });

  testWidgets('manual selection persists locale and source to prefs', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final localeService = LocaleService();
    await tester.pumpWidget(
      wrap(
        SettingsScreen(
          deps: appDeps,
          onLocaleChanged: (l, s) => localeService.saveLocale(l, source: s),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('app_locale'), 'en');
    expect(prefs.getString('app_locale_source'), 'manual');
    expect(prefs.getBool('language_decision_made'), isTrue);
  });

  testWidgets('a failing language change is handled without crashing', (
    tester,
  ) async {
    var callCount = 0;
    var fail = true;
    await tester.pumpWidget(
      wrap(
        SettingsScreen(
          deps: appDeps,
          onLocaleChanged: (locale, source) async {
            callCount++;
            if (fail) throw Exception('save failed');
          },
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    // The gesture Future did not complete with an unhandled error.
    expect(tester.takeException(), isNull);
    expect(callCount, 1);

    // The tiles are usable again; a subsequent tap re-invokes the callback.
    fail = false;
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(callCount, 2);
  });

  testWidgets('re-tap during a failing change is still ignored', (
    tester,
  ) async {
    final completer = Completer<void>();
    var callCount = 0;
    await tester.pumpWidget(
      wrap(
        SettingsScreen(
          deps: appDeps,
          onLocaleChanged: (locale, source) {
            callCount++;
            return completer.future;
          },
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('English'));
    await tester.pump();
    expect(callCount, 1);

    // Re-tap while the (eventually failing) change is in flight is ignored.
    await tester.tap(find.text('English'));
    await tester.pump();
    expect(callCount, 1);

    completer.completeError(Exception('save failed'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Available again after the failure resolves.
    await tester.tap(find.text('English'));
    await tester.pump();
    expect(callCount, 2);
  });
}
