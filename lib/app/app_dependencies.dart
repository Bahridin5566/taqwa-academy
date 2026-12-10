import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/core/l10n/locale_service.dart';
import 'package:taqwa_academy/core/setup/initial_setup_bootstrap.dart';
import 'package:taqwa_academy/core/setup/initial_setup_repository.dart';
import 'package:taqwa_academy/features/development/data/development_goal_repository.dart';
import 'package:taqwa_academy/features/development/data/development_path_repository.dart';
import 'package:taqwa_academy/features/development/data/development_path_service.dart';
import 'package:taqwa_academy/features/development/data/development_topic_service.dart';
import 'package:taqwa_academy/features/development/data/topics_catalog_service.dart';
import 'package:taqwa_academy/features/development/data/self_reflection_repository.dart';
import 'package:taqwa_academy/features/development/data/topic_study_repository.dart';
import 'package:taqwa_academy/features/journal/data/heart_journal_repository.dart';
import 'package:taqwa_academy/features/journal/data/heart_journal_service.dart';
import 'package:taqwa_academy/features/duas/data/dua_favorites_repository.dart';
import 'package:taqwa_academy/features/duas/data/duas_content_service.dart';
import 'package:taqwa_academy/features/home/domain/home_content.dart';
import 'package:taqwa_academy/features/learning/data/learning_content_service.dart';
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
import 'package:flutter/material.dart';

/// Root dependency container. Screens receive this (or parts of it) via constructors.
class AppDependencies {
  AppDependencies({
    required this.localeService,
    required this.notesRepository,
    required this.progressRepository,
    required this.developmentGoalRepository,
    required this.developmentPathRepository,
    required this.developmentPathService,
    required this.selfReflectionRepository,
    required this.heartJournalRepository,
    required this.heartJournalService,
    required this.developmentPracticeRepository,
    required this.topicStudyRepository,
    required this.topicsCatalogService,
    required this.prayerTimesService,
    required this.duaFavoritesRepository,
    required this.initialSetupRepository,
    required this.initialSetupCompleted,
    required Locale locale,
  }) : _locale = locale,
       learningContentService = LearningContentService(locale: locale),
       developmentTopicService = DevelopmentTopicService(locale: locale),
       homeContentService = HomeContentService(locale: locale),
       duasContentService = DuasContentService(locale: locale);

  final LocaleService localeService;
  final NotesRepository notesRepository;
  final LearningProgressRepository progressRepository;
  final DevelopmentGoalRepository developmentGoalRepository;
  final DevelopmentPathRepository developmentPathRepository;
  final DevelopmentPathService developmentPathService;
  final SelfReflectionRepository selfReflectionRepository;
  final HeartJournalRepository heartJournalRepository;
  final HeartJournalService heartJournalService;
  final DevelopmentPracticeRepository developmentPracticeRepository;
  final TopicStudyRepository topicStudyRepository;
  final LearningContentService learningContentService;
  final DevelopmentTopicService developmentTopicService;
  final HomeContentService homeContentService;
  final DuasContentService duasContentService;
  final TopicsCatalogService topicsCatalogService;
  final PrayerTimesService prayerTimesService;
  final DuaFavoritesRepository duaFavoritesRepository;
  final InitialSetupRepository initialSetupRepository;
  final bool initialSetupCompleted;

  Locale _locale;

  Locale get locale => _locale;

  Future<void> updateLocale(
    Locale locale, {
    LocaleSelectionSource source = LocaleSelectionSource.manual,
  }) async {
    _locale = locale;
    await localeService.saveLocale(locale, source: source);
    learningContentService.updateLocale(locale);
    developmentTopicService.updateLocale(locale);
    homeContentService.updateLocale(locale);
    duasContentService.updateLocale(locale);
    topicsCatalogService.updateLocale(locale);
    await topicsCatalogService.ensureLoaded();
    prayerTimesService.updateLocale(locale);
    await prayerTimesService.syncNotificationsFromCache();
  }

  static Future<AppDependencies> create({
    InitialSetupBootstrap? bootstrap,
  }) async {
    final localeService = LocaleService();
    final prefs = await SharedPreferences.getInstance();
    final bootstrapResult = await (bootstrap ?? const InitialSetupBootstrap())
        .resolve(prefs: prefs, localeService: localeService);
    final locale = bootstrapResult.locale;
    final initialSetupRepository = InitialSetupRepository(prefs);

    final goalRepository = DevelopmentGoalRepository(prefs);
    final pathRepository = DevelopmentPathRepository(prefs);
    final notificationService = await PrayerNotificationService.create();

    final progressRepo = LearningProgressRepository();
    await progressRepo.ensurePrayerCourseContentReset();
    await progressRepo.ensureDailyPrayersOverviewRemoved();

    final topicsCatalog = TopicsCatalogService(locale: locale);
    await topicsCatalog.ensureLoaded();

    final notesRepository = NotesRepository();
    final selfReflectionRepository = SelfReflectionRepository(prefs);
    final heartJournalRepository = HeartJournalRepository(prefs: prefs);

    return AppDependencies(
      localeService: localeService,
      notesRepository: notesRepository,
      progressRepository: progressRepo,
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
        notificationService: notificationService,
      ),
      duaFavoritesRepository: DuaFavoritesRepository(prefs),
      initialSetupRepository: initialSetupRepository,
      initialSetupCompleted: bootstrapResult.setupCompleted,
      locale: locale,
    );
  }
}
