import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/l10n/fallback_localizations.dart';
import 'package:taqwa_academy/core/l10n/locale_service.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/setup/initial_setup_repository.dart';
import 'package:taqwa_academy/features/development/data/development_goal_repository.dart';
import 'package:taqwa_academy/features/development/data/development_path_repository.dart';
import 'package:taqwa_academy/features/development/data/development_path_service.dart';
import 'package:taqwa_academy/features/development/data/self_reflection_repository.dart';
import 'package:taqwa_academy/features/development/data/topic_study_repository.dart';
import 'package:taqwa_academy/features/development/data/topics_catalog_service.dart';
import 'package:taqwa_academy/features/journal/data/heart_journal_repository.dart';
import 'package:taqwa_academy/features/journal/data/heart_journal_service.dart';
import 'package:taqwa_academy/features/duas/data/dua_favorites_repository.dart';
import 'package:taqwa_academy/features/duas/domain/dua_detail_route_args.dart';
import 'package:taqwa_academy/features/duas/presentation/screens/duas_screens.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_calendar_cache_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_geolocation_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_location_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_notification_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_schedule_metadata_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_settings_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_cache_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_service.dart';
import 'package:taqwa_academy/shared/data/learning_progress_repository.dart';
import 'package:taqwa_academy/shared/data/notes_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDependencies deps;
  DuaDetailRouteArgs? capturedArgs;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await AppLocalizations.delegate.load(const Locale('ru'));
    final prefs = await SharedPreferences.getInstance();
    final goalRepository = DevelopmentGoalRepository(prefs);
    final pathRepository = DevelopmentPathRepository(prefs);
    final topicsCatalog = TopicsCatalogService(locale: const Locale('ru'));
    final notesRepository = NotesRepository();
    final selfReflectionRepository = SelfReflectionRepository(prefs);
    final heartJournalRepository = HeartJournalRepository.inMemory();
    deps = AppDependencies(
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

  Widget wrap(Widget child) {
    return MaterialApp(
      locale: const Locale('ru'),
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
      onGenerateRoute: (settings) {
        if (settings.name == AppRoutes.duaDetail) {
          capturedArgs = DuaDetailRouteArgs.parse(settings.arguments);
          return MaterialPageRoute<void>(
            settings: settings,
            builder:
                (_) => Scaffold(
                  appBar: AppBar(
                    title: Text('detail:${capturedArgs!.itemId}'),
                  ),
                ),
          );
        }
        return null;
      },
      home: child,
    );
  }

  testWidgets('section dua tile opens detail with section context', (
    tester,
  ) async {
    capturedArgs = null;
    await tester.pumpWidget(
      wrap(
        DuasSectionScreen(
          deps: deps,
          sectionId: 'before_sleep',
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Дуа перед сном'), findsOneWidget);
    await tester.tap(find.text('Дуа перед сном'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(capturedArgs, isNotNull);
    expect(capturedArgs!.itemId, 'before_sleep_dua');
    expect(capturedArgs!.catalogTitle, 'Дуа перед сном');
    expect(capturedArgs!.sectionId, 'before_sleep');
    expect(find.text('detail:before_sleep_dua'), findsOneWidget);
  });
}
