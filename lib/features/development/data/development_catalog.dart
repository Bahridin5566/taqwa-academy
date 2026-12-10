import 'package:taqwa_academy/features/development/domain/development_area.dart';
import 'package:taqwa_academy/features/development/domain/development_goal.dart';
import 'package:taqwa_academy/features/development/domain/development_path.dart';
import 'package:taqwa_academy/features/development/domain/development_practice.dart';
import 'package:taqwa_academy/features/development/domain/development_topic.dart';

/// Static catalog of development areas, goals, paths, and practices.
class DevelopmentCatalog {
  DevelopmentCatalog._();

  static const String goalLearnPrayer = 'learn_prayer';
  static const String goalImproveCharacter = 'improve_character';
  static const String goalStartRepentance = 'start_repentance';
  static const String goalDevelopPatience = 'develop_patience';

  static const String resourcePrayerCourse = 'prayer_step_by_step';
  static const String resourceEncyclopedia = 'encyclopedia_character';
  static const String patienceChapterId = '05-sabr';

  static const practicePauseBeforeResponse = 'pause_before_response';
  static const practiceObserveTrigger = 'observe_impatience_trigger';
  static const practiceChooseCalmAction = 'choose_calm_action';

  static const List<String> patienceGoalMaterialChapterIds = [
    '05-sabr',
    '12-hilm',
    '18-tavakkul',
    '19-shukr',
    '20-rizo',
  ];

  static const List<String> patienceRelatedChapterIds = [
    '19-shukr',
    '18-tavakkul',
    '20-rizo',
    '12-hilm',
  ];

  static const List<String> patienceAwarenessPromptIds = [
    'patience_aware_1',
    'patience_aware_2',
    'patience_aware_3',
    'patience_aware_4',
    'patience_aware_5',
    'patience_aware_6',
  ];

  static const List<String> patienceFinalPromptIds = [
    'patience_final_1',
    'patience_final_2',
    'patience_final_3',
    'patience_final_4',
    'patience_final_5',
    'patience_final_6',
  ];

  static const List<String> patienceDailyPromptIds = [
    'patience_daily_day_1',
    'patience_daily_day_2',
    'patience_daily_day_3',
    'patience_daily_day_4',
    'patience_daily_day_5',
    'patience_daily_day_6',
    'patience_daily_day_7',
  ];

  static const List<String> patienceReadingFocusIds = [
    'patience_read_focus_1',
    'patience_read_focus_2',
    'patience_read_focus_3',
    'patience_read_focus_4',
  ];

  static const List<DevelopmentArea> areas = [
    DevelopmentArea(id: DevelopmentAreaId.faith, sortOrder: 1),
    DevelopmentArea(id: DevelopmentAreaId.worship, sortOrder: 2),
    DevelopmentArea(id: DevelopmentAreaId.heart, sortOrder: 3),
    DevelopmentArea(id: DevelopmentAreaId.character, sortOrder: 4),
    DevelopmentArea(id: DevelopmentAreaId.family, sortOrder: 5),
    DevelopmentArea(id: DevelopmentAreaId.lifeResponsibility, sortOrder: 6),
  ];

  /// Encyclopedia topics — user-facing catalog (Stage 4A).
  static const List<DevelopmentTopic> topics = [
    DevelopmentTopic(
      id: goalDevelopPatience,
      areaId: DevelopmentAreaId.character,
      contentFile: 'sabr',
      readingTimeMinutes: 25,
      encyclopediaChapterId: patienceChapterId,
    ),
  ];

  static const List<DevelopmentGoal> goals = [
    DevelopmentGoal(
      id: goalLearnPrayer,
      areaId: DevelopmentAreaId.worship,
      recommendedResourceIds: [resourcePrayerCourse],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 1,
      status: DevelopmentGoalStatus.available,
    ),
    DevelopmentGoal(
      id: goalImproveCharacter,
      areaId: DevelopmentAreaId.character,
      recommendedResourceIds: [resourceEncyclopedia],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 2,
      status: DevelopmentGoalStatus.available,
    ),
    DevelopmentGoal(
      id: goalStartRepentance,
      areaId: DevelopmentAreaId.heart,
      recommendedResourceIds: [],
      recommendedPracticeIds: ['daily_istighfar'],
      recommendedHabitIds: [],
      priority: 3,
      status: DevelopmentGoalStatus.available,
    ),
    DevelopmentGoal(
      id: goalDevelopPatience,
      areaId: DevelopmentAreaId.character,
      recommendedResourceIds: [resourceEncyclopedia],
      recommendedPracticeIds: [
        practicePauseBeforeResponse,
        practiceObserveTrigger,
        practiceChooseCalmAction,
      ],
      recommendedHabitIds: [],
      priority: 4,
      status: DevelopmentGoalStatus.available,
    ),
    // Draft / hidden goals — catalog only, not shown in MVP UI.
    DevelopmentGoal(
      id: 'start_five_prayers',
      areaId: DevelopmentAreaId.worship,
      recommendedResourceIds: [resourcePrayerCourse],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 10,
      status: DevelopmentGoalStatus.hidden,
    ),
    DevelopmentGoal(
      id: 'fix_prayer_preparation',
      areaId: DevelopmentAreaId.worship,
      recommendedResourceIds: [resourcePrayerCourse],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 11,
      status: DevelopmentGoalStatus.hidden,
    ),
    DevelopmentGoal(
      id: 'overcome_anger',
      areaId: DevelopmentAreaId.character,
      recommendedResourceIds: [],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 20,
      status: DevelopmentGoalStatus.draft,
    ),
    DevelopmentGoal(
      id: 'overcome_envy',
      areaId: DevelopmentAreaId.heart,
      recommendedResourceIds: [resourceEncyclopedia],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 21,
      status: DevelopmentGoalStatus.draft,
    ),
    DevelopmentGoal(
      id: 'overcome_arrogance',
      areaId: DevelopmentAreaId.heart,
      recommendedResourceIds: [resourceEncyclopedia],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 22,
      status: DevelopmentGoalStatus.draft,
    ),
    DevelopmentGoal(
      id: 'become_sincere',
      areaId: DevelopmentAreaId.heart,
      recommendedResourceIds: [resourceEncyclopedia],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 23,
      status: DevelopmentGoalStatus.draft,
    ),
    DevelopmentGoal(
      id: 'learn_patience',
      areaId: DevelopmentAreaId.character,
      recommendedResourceIds: [resourceEncyclopedia],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 24,
      status: DevelopmentGoalStatus.draft,
    ),
    DevelopmentGoal(
      id: 'become_grateful',
      areaId: DevelopmentAreaId.character,
      recommendedResourceIds: [resourceEncyclopedia],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 25,
      status: DevelopmentGoalStatus.draft,
    ),
    DevelopmentGoal(
      id: 'learn_tawakkul',
      areaId: DevelopmentAreaId.character,
      recommendedResourceIds: [],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 26,
      status: DevelopmentGoalStatus.draft,
    ),
    DevelopmentGoal(
      id: 'strengthen_faith',
      areaId: DevelopmentAreaId.faith,
      recommendedResourceIds: [],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 30,
      status: DevelopmentGoalStatus.draft,
    ),
    DevelopmentGoal(
      id: 'improve_parents_relations',
      areaId: DevelopmentAreaId.family,
      recommendedResourceIds: [],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 40,
      status: DevelopmentGoalStatus.draft,
    ),
    DevelopmentGoal(
      id: 'be_better_spouse',
      areaId: DevelopmentAreaId.family,
      recommendedResourceIds: [],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 41,
      status: DevelopmentGoalStatus.draft,
    ),
    DevelopmentGoal(
      id: 'be_better_parent',
      areaId: DevelopmentAreaId.family,
      recommendedResourceIds: [],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 42,
      status: DevelopmentGoalStatus.draft,
    ),
    DevelopmentGoal(
      id: 'read_quran_regularly',
      areaId: DevelopmentAreaId.faith,
      recommendedResourceIds: [],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 31,
      status: DevelopmentGoalStatus.draft,
    ),
    DevelopmentGoal(
      id: 'dhikr_habit',
      areaId: DevelopmentAreaId.faith,
      recommendedResourceIds: [],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 32,
      status: DevelopmentGoalStatus.draft,
    ),
    DevelopmentGoal(
      id: 'honest_trade',
      areaId: DevelopmentAreaId.lifeResponsibility,
      recommendedResourceIds: [],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 50,
      status: DevelopmentGoalStatus.draft,
    ),
    DevelopmentGoal(
      id: 'fix_relatives_relations',
      areaId: DevelopmentAreaId.family,
      recommendedResourceIds: [],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 43,
      status: DevelopmentGoalStatus.draft,
    ),
    DevelopmentGoal(
      id: 'truthfulness',
      areaId: DevelopmentAreaId.character,
      recommendedResourceIds: [resourceEncyclopedia],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 27,
      status: DevelopmentGoalStatus.draft,
    ),
    DevelopmentGoal(
      id: 'gentleness',
      areaId: DevelopmentAreaId.character,
      recommendedResourceIds: [resourceEncyclopedia],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 28,
      status: DevelopmentGoalStatus.draft,
    ),
    DevelopmentGoal(
      id: 'humility',
      areaId: DevelopmentAreaId.character,
      recommendedResourceIds: [resourceEncyclopedia],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 29,
      status: DevelopmentGoalStatus.draft,
    ),
    DevelopmentGoal(
      id: 'fight_showing_off',
      areaId: DevelopmentAreaId.heart,
      recommendedResourceIds: [resourceEncyclopedia],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 23,
      status: DevelopmentGoalStatus.draft,
    ),
    DevelopmentGoal(
      id: 'fight_worldly_attachment',
      areaId: DevelopmentAreaId.heart,
      recommendedResourceIds: [],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 24,
      status: DevelopmentGoalStatus.draft,
    ),
    DevelopmentGoal(
      id: 'fear_and_hope',
      areaId: DevelopmentAreaId.heart,
      recommendedResourceIds: [],
      recommendedPracticeIds: [],
      recommendedHabitIds: [],
      priority: 25,
      status: DevelopmentGoalStatus.draft,
    ),
  ];

  static const List<DevelopmentPractice> practices = [
    DevelopmentPractice(
      id: 'daily_istighfar',
      type: DevelopmentPracticeType.habit,
      areaId: DevelopmentAreaId.heart,
      status: DevelopmentPracticeStatus.draft,
    ),
    DevelopmentPractice(
      id: practicePauseBeforeResponse,
      type: DevelopmentPracticeType.action,
      areaId: DevelopmentAreaId.character,
      status: DevelopmentPracticeStatus.available,
    ),
    DevelopmentPractice(
      id: practiceObserveTrigger,
      type: DevelopmentPracticeType.observation,
      areaId: DevelopmentAreaId.character,
      status: DevelopmentPracticeStatus.available,
    ),
    DevelopmentPractice(
      id: practiceChooseCalmAction,
      type: DevelopmentPracticeType.action,
      areaId: DevelopmentAreaId.character,
      status: DevelopmentPracticeStatus.available,
    ),
  ];

  static List<DevelopmentPractice> get patiencePractices =>
      practices
          .where(
            (p) =>
                p.status == DevelopmentPracticeStatus.available &&
                p.areaId == DevelopmentAreaId.character &&
                p.id != 'daily_istighfar',
          )
          .toList();

  static const List<String> subGoalsForImproveCharacter = [goalDevelopPatience];

  static bool isFullInteractivePath(String goalId) =>
      goalId == goalDevelopPatience;

  static List<DevelopmentArea> get visibleAreas =>
      areas.where((a) => a.isVisible).toList();

  static List<DevelopmentGoal> get availableGoals =>
      goals.where((g) => g.isVisible).toList();

  static List<DevelopmentGoal> get topLevelSelectableGoals =>
      availableGoals.where((g) => g.id != goalDevelopPatience).toList();

  static DevelopmentGoal? goalById(String id) {
    for (final goal in goals) {
      if (goal.id == id) return goal;
    }
    return null;
  }

  static List<DevelopmentGoal> goalsForArea(
    DevelopmentAreaId areaId, {
    bool includeDraft = false,
  }) {
    return goals
        .where(
          (g) =>
              g.areaId == areaId &&
              (g.isVisible ||
                  (includeDraft && g.status == DevelopmentGoalStatus.draft)),
        )
        .toList()
      ..sort((a, b) => a.priority.compareTo(b.priority));
  }

  static DevelopmentPath pathForGoal(String goalId) {
    switch (goalId) {
      case goalLearnPrayer:
        return const DevelopmentPath(
          goalId: goalLearnPrayer,
          steps: [
            DevelopmentPathStep(
              id: 'learn_prayer_step_1',
              type: DevelopmentPathStepType.understand,
              sortOrder: 1,
              resourceId: resourcePrayerCourse,
            ),
            DevelopmentPathStep(
              id: 'learn_prayer_step_2',
              type: DevelopmentPathStepType.aware,
              sortOrder: 2,
              resourceId: resourcePrayerCourse,
            ),
            DevelopmentPathStep(
              id: 'learn_prayer_step_3',
              type: DevelopmentPathStepType.practice,
              sortOrder: 3,
              resourceId: resourcePrayerCourse,
            ),
            DevelopmentPathStep(
              id: 'learn_prayer_step_4',
              type: DevelopmentPathStepType.habit,
              sortOrder: 4,
            ),
            DevelopmentPathStep(
              id: 'learn_prayer_step_5',
              type: DevelopmentPathStepType.selfCheck,
              sortOrder: 5,
              resourceId: resourcePrayerCourse,
            ),
            DevelopmentPathStep(
              id: 'learn_prayer_step_6',
              type: DevelopmentPathStepType.continueDevelopment,
              sortOrder: 6,
            ),
          ],
        );
      case goalImproveCharacter:
        return const DevelopmentPath(
          goalId: goalImproveCharacter,
          steps: [
            DevelopmentPathStep(
              id: 'improve_character_step_1',
              type: DevelopmentPathStepType.understand,
              sortOrder: 1,
              resourceId: resourceEncyclopedia,
            ),
            DevelopmentPathStep(
              id: 'improve_character_step_2',
              type: DevelopmentPathStepType.aware,
              sortOrder: 2,
              resourceId: resourceEncyclopedia,
            ),
            DevelopmentPathStep(
              id: 'improve_character_step_3',
              type: DevelopmentPathStepType.practice,
              sortOrder: 3,
              resourceId: resourceEncyclopedia,
            ),
            DevelopmentPathStep(
              id: 'improve_character_step_4',
              type: DevelopmentPathStepType.habit,
              sortOrder: 4,
            ),
            DevelopmentPathStep(
              id: 'improve_character_step_5',
              type: DevelopmentPathStepType.selfCheck,
              sortOrder: 5,
            ),
            DevelopmentPathStep(
              id: 'improve_character_step_6',
              type: DevelopmentPathStepType.continueDevelopment,
              sortOrder: 6,
              resourceId: resourceEncyclopedia,
            ),
          ],
        );
      case goalStartRepentance:
        return const DevelopmentPath(
          goalId: goalStartRepentance,
          steps: [
            DevelopmentPathStep(
              id: 'repentance_step_1',
              type: DevelopmentPathStepType.understand,
              sortOrder: 1,
            ),
            DevelopmentPathStep(
              id: 'repentance_step_2',
              type: DevelopmentPathStepType.aware,
              sortOrder: 2,
            ),
            DevelopmentPathStep(
              id: 'repentance_step_3',
              type: DevelopmentPathStepType.practice,
              sortOrder: 3,
            ),
            DevelopmentPathStep(
              id: 'repentance_step_4',
              type: DevelopmentPathStepType.habit,
              sortOrder: 4,
              practiceId: 'daily_istighfar',
            ),
            DevelopmentPathStep(
              id: 'repentance_step_5',
              type: DevelopmentPathStepType.selfCheck,
              sortOrder: 5,
            ),
            DevelopmentPathStep(
              id: 'repentance_step_6',
              type: DevelopmentPathStepType.continueDevelopment,
              sortOrder: 6,
            ),
          ],
        );
      case goalDevelopPatience:
        return const DevelopmentPath(
          goalId: goalDevelopPatience,
          steps: [
            DevelopmentPathStep(
              id: 'patience_step_1',
              type: DevelopmentPathStepType.understand,
              sortOrder: 1,
              resourceId: resourceEncyclopedia,
              positionId: patienceChapterId,
            ),
            DevelopmentPathStep(
              id: 'patience_step_2',
              type: DevelopmentPathStepType.aware,
              sortOrder: 2,
            ),
            DevelopmentPathStep(
              id: 'patience_step_3',
              type: DevelopmentPathStepType.practice,
              sortOrder: 3,
            ),
            DevelopmentPathStep(
              id: 'patience_step_4',
              type: DevelopmentPathStepType.habit,
              sortOrder: 4,
            ),
            DevelopmentPathStep(
              id: 'patience_step_5',
              type: DevelopmentPathStepType.selfCheck,
              sortOrder: 5,
            ),
            DevelopmentPathStep(
              id: 'patience_step_6',
              type: DevelopmentPathStepType.continueDevelopment,
              sortOrder: 6,
            ),
          ],
        );
      default:
        return DevelopmentPath(goalId: goalId, steps: const []);
    }
  }

  static bool goalHasMaterial(String goalId) {
    final goal = goalById(goalId);
    if (goal == null) return false;
    return goal.recommendedResourceIds.isNotEmpty;
  }

  static List<DevelopmentTopic> topicsForArea(DevelopmentAreaId areaId) =>
      topics.where((t) => t.areaId == areaId).toList();

  static List<DevelopmentTopic> availableTopicsForArea(
    DevelopmentAreaId areaId,
  ) => topicsForArea(areaId).where((t) => t.isAvailable).toList();

  static DevelopmentTopic? topicById(String id) {
    for (final topic in topics) {
      if (topic.id == id) return topic;
    }
    return null;
  }
}
