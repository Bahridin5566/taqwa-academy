import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/l10n/locale_service.dart';
import 'package:taqwa_academy/core/setup/initial_setup_repository.dart';
import 'package:taqwa_academy/features/development/data/development_goal_repository.dart';
import 'package:taqwa_academy/features/development/data/development_path_repository.dart';
import 'package:taqwa_academy/features/development/data/development_path_service.dart';
import 'package:taqwa_academy/features/development/data/self_reflection_repository.dart';
import 'package:taqwa_academy/features/development/data/topic_study_repository.dart';
import 'package:taqwa_academy/features/development/data/topics_catalog_service.dart';
import 'package:taqwa_academy/features/duas/data/dua_favorites_repository.dart';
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
import 'package:taqwa_academy/shared/data/learning_progress_repository.dart';
import 'package:taqwa_academy/shared/data/notes_repository.dart';

Future<AppDependencies> buildHeartJournalTestDependencies({
  required SharedPreferences prefs,
  Locale locale = const Locale('ru'),
  NotesRepository? notesRepository,
  HeartJournalRepository? heartJournalRepository,
  SelfReflectionRepository? selfReflectionRepository,
  bool loadTopicsCatalog = false,
}) async {
  final goalRepository = DevelopmentGoalRepository(prefs);
  final pathRepository = DevelopmentPathRepository(prefs);
  final topicsCatalog = TopicsCatalogService(locale: locale);
  if (loadTopicsCatalog) {
    await topicsCatalog.ensureLoaded();
  }
  final notes = notesRepository ?? NotesRepository.inMemory();
  final selfReflection =
      selfReflectionRepository ?? SelfReflectionRepository(prefs);
  final heartJournal =
      heartJournalRepository ?? HeartJournalRepository.inMemory();

  return AppDependencies(
    localeService: LocaleService(),
    notesRepository: notes,
    progressRepository: LearningProgressRepository(),
    developmentGoalRepository: goalRepository,
    developmentPathRepository: pathRepository,
    developmentPathService: DevelopmentPathService(
      goalRepository: goalRepository,
      pathRepository: pathRepository,
    ),
    selfReflectionRepository: selfReflection,
    heartJournalRepository: heartJournal,
    heartJournalService: HeartJournalService(
      heartJournalRepository: heartJournal,
      selfReflectionRepository: selfReflection,
      notesRepository: notes,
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
    ),
    duaFavoritesRepository: DuaFavoritesRepository(prefs),
    initialSetupRepository: InitialSetupRepository(prefs),
    initialSetupCompleted: true,
    locale: locale,
  );
}

HeartJournalService buildHeartJournalService({
  SharedPreferences? prefs,
  NotesRepository? notesRepository,
  HeartJournalRepository? heartJournalRepository,
  SelfReflectionRepository? selfReflectionRepository,
  TopicsCatalogService? topicsCatalogService,
  Locale locale = const Locale('ru'),
}) {
  final resolvedPrefs = prefs;
  final notes = notesRepository ?? NotesRepository.inMemory();
  final heartJournal =
      heartJournalRepository ?? HeartJournalRepository.inMemory();
  final selfReflection =
      selfReflectionRepository ??
      SelfReflectionRepository(resolvedPrefs ?? _EmptyPrefs());
  final catalog = topicsCatalogService ?? TopicsCatalogService(locale: locale);

  return HeartJournalService(
    heartJournalRepository: heartJournal,
    selfReflectionRepository: selfReflection,
    notesRepository: notes,
    topicsCatalogService: catalog,
  );
}

class _EmptyPrefs implements SharedPreferences {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

const heartJournalLocalizationKeys = [
  'heartJournalNewEntry',
  'heartJournalFilterAll',
  'heartJournalFilterReflections',
  'heartJournalFilterMaterialNotes',
  'heartJournalCreateFirstEntry',
  'heartJournalAnswerDailyQuestion',
  'heartJournalAnswerInJournal',
  'heartJournalFreeEntryTitle',
  'heartJournalTopicReflectionTitle',
  'heartJournalEditEntry',
  'heartJournalDeleteEntry',
  'heartJournalDeleteEntryMessage',
  'heartJournalEmptyTitle',
  'heartJournalEmptyMessage',
  'heartJournalEntryHint',
  'heartJournalEntryTitleHint',
  'heartJournalOpenSource',
];
