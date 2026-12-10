/// Central route names for the app shell and tab navigators.
abstract final class AppRoutes {
  // Home tab
  static const home = '/';
  static const prayerTimes = '/home/prayer-times';
  static const prayerLocation = '/home/prayer-location';
  static const prayerTimesSettings = '/home/prayer-times-settings';
  static const sectionHub = '/section';
  static const duasHub = '/duas';
  static const duaDetail = '/duas/item';
  static const duasSection = '/duas/section';
  static const duasFavorites = '/duas/favorites';
  static const goalSelection = '/development/goals';
  static const activePath = '/development/path';
  static const patiencePath = '/development/patience';
  static const characterSubgoals = '/development/character-subgoals';
  static const practiceSelection = '/development/practice-selection';
  static const dailyPractice = '/development/daily-practice';
  static const selfReflection = '/development/self-reflection';
  static const pathCompletion = '/development/path-completion';
  static const myReflections = '/my/reflections';
  static const heartJournal = '/heart-journal';
  static const heartJournalEntry = '/heart-journal/entry';
  static const developmentArea = '/development/area';
  static const ridhaPath = '/ridha-path';
  static const ridhaPathStage = '/ridha-path/stage';

  // Development tab
  static const development = '/';

  // Learning tab — all materials open here
  static const learning = '/';
  static const resourceContents = '/resource/contents';
  static const learningContent = '/resource/content';

  // My tab (formerly favorites)
  static const my = '/';

  // Settings tab
  static const settings = '/';
}
