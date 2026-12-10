import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/catalog/learning_catalog.dart';
import 'package:taqwa_academy/core/l10n/fallback_localizations.dart';
import 'package:taqwa_academy/core/l10n/locale_service.dart';
import 'package:taqwa_academy/core/setup/initial_setup_repository.dart';
import 'package:taqwa_academy/features/duas/data/dua_favorites_repository.dart';
import 'package:taqwa_academy/features/development/data/development_goal_repository.dart';
import 'package:taqwa_academy/features/development/data/development_path_repository.dart';
import 'package:taqwa_academy/features/development/data/development_path_service.dart';
import 'package:taqwa_academy/features/development/data/self_reflection_repository.dart';
import 'package:taqwa_academy/features/development/data/topic_study_repository.dart';
import 'package:taqwa_academy/features/development/data/topics_catalog_service.dart';
import 'package:taqwa_academy/features/journal/data/heart_journal_repository.dart';
import 'package:taqwa_academy/features/journal/data/heart_journal_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_calendar_cache_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_calendar_validator.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_month_calendar.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_schedule_builder.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/shuroiulamo_response_parser.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_geolocation_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_location_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_notification_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_schedule_metadata_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_settings_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_cache_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_service.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_location.dart';
import 'package:taqwa_academy/shared/data/notes_repository.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:taqwa_academy/features/prayer_times/domain/prayer_notification_id.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_notification_settings.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/screens/prayer_times_screen.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/screens/prayer_times_settings_screen.dart';
import 'package:taqwa_academy/shared/data/learning_progress_repository.dart';

import 'features/prayer_times/official/fixtures/july_2026_fixture.dart';
import 'support/standards_test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TopicsCatalogService sharedTopicsCatalog;
  late AppDependencies depsWithoutLocation;
  late AppDependencies depsWithLocation;

  setUpAll(() async {
    tz_data.initializeTimeZones();
    await AppLocalizations.delegate.load(const Locale('tg'));
    SharedPreferences.setMockInitialValues({});
    sharedTopicsCatalog = TopicsCatalogService(locale: const Locale('tg'));
    await sharedTopicsCatalog.ensureLoaded();
    depsWithoutLocation = await _testDeps(
      topicsCatalog: sharedTopicsCatalog,
    );
    depsWithLocation = await _testDeps(
      topicsCatalog: sharedTopicsCatalog,
      withLocation: true,
    );
    await depsWithLocation.prayerTimesService.refreshSchedules();
  });

  Widget wrap(Widget child, {Locale locale = const Locale('tg')}) {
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
      home: MediaQuery(
        data: const MediaQueryData(size: Size(360, 800)),
        child: Scaffold(body: child),
      ),
    );
  }

  group('Stage 7B UI cleanup', () {
    testWidgets('notification settings have no debug or test buttons', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(PrayerTimesSettingsScreen(deps: depsWithoutLocation)),
      );
      await tester.pump();

      expect(find.text('Notification diagnostics (6M)'), findsNothing);
      expect(find.text('Санҷиши огоҳӣ'), findsNothing);
      expect(find.text('Проверить уведомление'), findsNothing);
      expect(find.text('Test notification'), findsNothing);
      expect(find.textContaining('Debug:'), findsNothing);
      expect(find.text('Огоҳиҳо'), findsOneWidget);
    });

    testWidgets('prayer times screen has no five daily prayers button', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(PrayerTimesScreen(deps: depsWithLocation)),
      );
      await tester.pump();
      await tester.scrollUntilVisible(find.text('Танзимоти ҳисоб'), 120);
      await tester.pump();

      expect(find.text('Панҷ намози ҳаррӯза'), findsNothing);
      expect(find.text('Пять ежедневных намазов'), findsNothing);
      expect(find.text('Five daily prayers'), findsNothing);
      expect(find.text('Besh vaqt namoz'), findsNothing);
      expect(find.text('Тағйири макон'), findsOneWidget);
      expect(find.text('Танзимоти ҳисоб'), findsOneWidget);
    });

    test('diagnostic route constant removed from AppRoutes', () {
      final source =
          File('lib/core/navigation/app_routes.dart').readAsStringSync();
      expect(source.contains('fiveDailyPrayers'), isFalse);
    });

    test('FiveDailyPrayersScreen source removed', () {
      expect(
        File(
          'lib/features/home/presentation/screens/five_daily_prayers_screen.dart',
        ).existsSync(),
        isFalse,
      );
    });
  });

  group('Stage 7B content removal', () {
    test('prayer_daily_overview folders removed in all locales', () {
      final root = projectRoot();
      for (final locale in contentLocales) {
        expect(
          Directory(
            '$root/assets/content/$locale/prayer_daily_overview',
          ).existsSync(),
          isFalse,
          reason: locale,
        );
      }
    });

    test('daily_prayers_overview not in LearningCatalog', () {
      expect(
        LearningCatalog.findById(
          LearningProgressRepository.dailyPrayersOverviewResourceId,
        ),
        isNull,
      );
    });

    test('old progress migration clears daily_prayers_overview', () async {
      SharedPreferences.setMockInitialValues({
        'learning_progress_daily_prayers_overview_last_position':
            'daily_prayers_overview',
        'learning_progress_daily_prayers_overview_completed': [
          'daily_prayers_overview',
        ],
      });
      final repo = LearningProgressRepository();
      await repo.ensureDailyPrayersOverviewRemoved();
      final progress = await repo.getProgress(
        LearningProgressRepository.dailyPrayersOverviewResourceId,
      );
      expect(progress.lastPositionId, isNull);
      expect(progress.completedLessonIds, isEmpty);
    });

    test('overview not in LearningCatalog continue candidates', () {
      for (final resource in LearningCatalog.availableResources) {
        expect(
          resource.id,
          isNot(LearningProgressRepository.dailyPrayersOverviewResourceId),
        );
      }
    });
  });

  group('Stage 7B notification internals preserved', () {
    test('real worship notifications still planned', () async {
      const parser = ShuroiulamoResponseParser();
      const builder = OfficialScheduleBuilder();
      final day =
          builder.buildDay(
            calendar: buildOfficialMonthCalendar(
              year: 2026,
              month: 7,
              parsedDays: parser.parseMonth(kJuly2026SampleRow),
              validation: const OfficialCalendarValidationResult(
                status: OfficialCalendarValidationStatus.valid,
              ),
              fetchedAt: DateTime.utc(2026, 7, 14),
              sourceUrl: 'https://www.shuroiulamo.tj/tj/namaz',
            ),
            date: DateTime(2026, 7, 14),
            offsetMinutes: 0,
            timezoneId: 'Asia/Dushanbe',
          )!;
      final service = PrayerNotificationService.forTesting();
      final planned = await service.reschedule(
        schedules: [day],
        settings: const PrayerNotificationSettings(masterEnabled: true),
        timezoneId: 'Asia/Dushanbe',
        notificationTitle: 'Prayer',
        bodyForPrayer: (_) => 'body',
        nowUtc: DateTime.utc(2026, 7, 13, 21),
      );
      expect(planned.length, 5);
      expect(
        planned.map((p) => p.notificationId),
        everyElement(lessThan(PrayerNotificationIds.maxPrayerId + 1)),
      );
    });

    test('PrayerNotificationIds has no debug test IDs', () {
      final source =
          File(
            'lib/features/prayer_times/domain/prayer_notification_id.dart',
          ).readAsStringSync();
      expect(source.contains('testId'), isFalse);
      expect(source.contains('99997'), isFalse);
      expect(source.contains('99998'), isFalse);
      expect(source.contains('99999'), isFalse);
    });

    test('PrayerNotificationService has no showTestNotification', () {
      final source =
          File(
            'lib/features/prayer_times/data/prayer_notification_service.dart',
          ).readAsStringSync();
      expect(source.contains('showTestNotification'), isFalse);
      expect(source.contains('scheduleDebugNotificationIn2Minutes'), isFalse);
      expect(source.contains('scheduleAsrDebugCopy'), isFalse);
    });
  });
}

Future<AppDependencies> _testDeps({
  required TopicsCatalogService topicsCatalog,
  bool withLocation = false,
}) async {
  final prefs = await SharedPreferences.getInstance();
  if (withLocation) {
    await PrayerLocationRepository(prefs).save(
      PrayerLocation(
        latitude: 38.5598,
        longitude: 68.787,
        cityName: 'Dushanbe',
        countryName: 'Tajikistan',
        countryCode: 'TJ',
        timezoneId: 'Asia/Dushanbe',
        updatedAt: DateTime.utc(2026, 7, 14),
        source: PrayerLocationSource.manual,
        matchedRegionId: 'dushanbe',
      ),
    );
  }
  final goalRepository = DevelopmentGoalRepository(prefs);
  final pathRepository = DevelopmentPathRepository(prefs);
  final notesRepository = NotesRepository();
  final selfReflectionRepository = SelfReflectionRepository(prefs);
  final heartJournalRepository = HeartJournalRepository.inMemory();
  return AppDependencies(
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
    )..updateLocale(const Locale('tg')),
    duaFavoritesRepository: DuaFavoritesRepository(prefs),
    initialSetupRepository: InitialSetupRepository(prefs),
    initialSetupCompleted: true,
    locale: const Locale('tg'),
  );
}
