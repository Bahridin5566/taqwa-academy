import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:taqwa_academy/features/development/data/topics_catalog_service.dart';
import 'package:taqwa_academy/features/development/domain/development_area.dart';
import 'package:taqwa_academy/features/development/domain/development_path.dart';

/// Locale-aware labels for development catalog IDs.
class DevelopmentStrings {
  DevelopmentStrings(this.l10n, {TopicsCatalogService? topicsCatalog})
    : _topicsCatalog = topicsCatalog;

  final AppLocalizations l10n;
  final TopicsCatalogService? _topicsCatalog;

  String areaTitle(DevelopmentAreaId id) => switch (id) {
    DevelopmentAreaId.faith => l10n.devAreaFaith,
    DevelopmentAreaId.worship => l10n.devAreaWorship,
    DevelopmentAreaId.heart => l10n.devAreaHeart,
    DevelopmentAreaId.character => l10n.devAreaCharacter,
    DevelopmentAreaId.family => l10n.devAreaFamily,
    DevelopmentAreaId.lifeResponsibility => l10n.devAreaLife,
  };

  String areaDescription(DevelopmentAreaId id) => switch (id) {
    DevelopmentAreaId.faith => l10n.devAreaFaithDesc,
    DevelopmentAreaId.worship => l10n.devAreaWorshipDesc,
    DevelopmentAreaId.heart => l10n.devAreaHeartDesc,
    DevelopmentAreaId.character => l10n.devAreaCharacterDesc,
    DevelopmentAreaId.family => l10n.devAreaFamilyDesc,
    DevelopmentAreaId.lifeResponsibility => l10n.devAreaLifeDesc,
  };

  String goalTitle(String goalId) => switch (goalId) {
    'learn_prayer' => l10n.devGoalLearnPrayerTitle,
    'improve_character' => l10n.devGoalImproveCharacterTitle,
    'start_repentance' => l10n.devGoalStartRepentanceTitle,
    'develop_patience' => l10n.devGoalDevelopPatienceTitle,
    'start_five_prayers' => l10n.devGoalStartFivePrayersTitle,
    'fix_prayer_preparation' => l10n.devGoalFixPrayerPrepTitle,
    'overcome_anger' => l10n.devGoalOvercomeAngerTitle,
    'overcome_envy' => l10n.devGoalOvercomeEnvyTitle,
    'overcome_arrogance' => l10n.devGoalOvercomeArroganceTitle,
    'become_sincere' => l10n.devGoalBecomeSincereTitle,
    'learn_patience' => l10n.devGoalLearnPatienceTitle,
    'become_grateful' => l10n.devGoalBecomeGratefulTitle,
    'learn_tawakkul' => l10n.devGoalLearnTawakkulTitle,
    'strengthen_faith' => l10n.devGoalStrengthenFaithTitle,
    'improve_parents_relations' => l10n.devGoalImproveParentsTitle,
    'be_better_spouse' => l10n.devGoalBetterSpouseTitle,
    'be_better_parent' => l10n.devGoalBetterParentTitle,
    'read_quran_regularly' => l10n.devGoalReadQuranTitle,
    'dhikr_habit' => l10n.devGoalDhikrHabitTitle,
    'honest_trade' => l10n.devGoalHonestTradeTitle,
    'fix_relatives_relations' => l10n.devGoalFixRelativesTitle,
    'truthfulness' => l10n.devGoalTruthfulnessTitle,
    'gentleness' => l10n.devGoalGentlenessTitle,
    'humility' => l10n.devGoalHumilityTitle,
    'fight_showing_off' => l10n.devGoalFightShowingOffTitle,
    'fight_worldly_attachment' => l10n.devGoalFightWorldlyTitle,
    'fear_and_hope' => l10n.devGoalFearHopeTitle,
    _ => goalId,
  };

  String goalDescription(String goalId) => switch (goalId) {
    'learn_prayer' => l10n.devGoalLearnPrayerDesc,
    'improve_character' => l10n.devGoalImproveCharacterDesc,
    'start_repentance' => l10n.devGoalStartRepentanceDesc,
    'develop_patience' => l10n.devGoalDevelopPatienceDesc,
    'start_five_prayers' => l10n.devGoalStartFivePrayersDesc,
    'fix_prayer_preparation' => l10n.devGoalFixPrayerPrepDesc,
    'overcome_anger' => l10n.devGoalOvercomeAngerDesc,
    'overcome_envy' => l10n.devGoalOvercomeEnvyDesc,
    'overcome_arrogance' => l10n.devGoalOvercomeArroganceDesc,
    'become_sincere' => l10n.devGoalBecomeSincereDesc,
    'learn_patience' => l10n.devGoalLearnPatienceDesc,
    'become_grateful' => l10n.devGoalBecomeGratefulDesc,
    'learn_tawakkul' => l10n.devGoalLearnTawakkulDesc,
    'strengthen_faith' => l10n.devGoalStrengthenFaithDesc,
    'improve_parents_relations' => l10n.devGoalImproveParentsDesc,
    'be_better_spouse' => l10n.devGoalBetterSpouseDesc,
    'be_better_parent' => l10n.devGoalBetterParentDesc,
    'read_quran_regularly' => l10n.devGoalReadQuranDesc,
    'dhikr_habit' => l10n.devGoalDhikrHabitDesc,
    'honest_trade' => l10n.devGoalHonestTradeDesc,
    'fix_relatives_relations' => l10n.devGoalFixRelativesDesc,
    'truthfulness' => l10n.devGoalTruthfulnessDesc,
    'gentleness' => l10n.devGoalGentlenessDesc,
    'humility' => l10n.devGoalHumilityDesc,
    'fight_showing_off' => l10n.devGoalFightShowingOffDesc,
    'fight_worldly_attachment' => l10n.devGoalFightWorldlyDesc,
    'fear_and_hope' => l10n.devGoalFearHopeDesc,
    _ => '',
  };

  String stepTypeLabel(DevelopmentPathStepType type) => switch (type) {
    DevelopmentPathStepType.understand => l10n.devStepUnderstand,
    DevelopmentPathStepType.aware => l10n.devStepAware,
    DevelopmentPathStepType.practice => l10n.devStepPractice,
    DevelopmentPathStepType.habit => l10n.devStepHabit,
    DevelopmentPathStepType.selfCheck => l10n.devStepSelfCheck,
    DevelopmentPathStepType.continueDevelopment => l10n.devStepContinue,
  };

  String pathStepTitle(String stepId) => switch (stepId) {
    'learn_prayer_step_1' => l10n.devPathLearnPrayerStep1Title,
    'learn_prayer_step_2' => l10n.devPathLearnPrayerStep2Title,
    'learn_prayer_step_3' => l10n.devPathLearnPrayerStep3Title,
    'learn_prayer_step_4' => l10n.devPathLearnPrayerStep4Title,
    'learn_prayer_step_5' => l10n.devPathLearnPrayerStep5Title,
    'learn_prayer_step_6' => l10n.devPathLearnPrayerStep6Title,
    'improve_character_step_1' => l10n.devPathImproveCharacterStep1Title,
    'improve_character_step_2' => l10n.devPathImproveCharacterStep2Title,
    'improve_character_step_3' => l10n.devPathImproveCharacterStep3Title,
    'improve_character_step_4' => l10n.devPathImproveCharacterStep4Title,
    'improve_character_step_5' => l10n.devPathImproveCharacterStep5Title,
    'improve_character_step_6' => l10n.devPathImproveCharacterStep6Title,
    'repentance_step_1' => l10n.devPathRepentanceStep1Title,
    'repentance_step_2' => l10n.devPathRepentanceStep2Title,
    'repentance_step_3' => l10n.devPathRepentanceStep3Title,
    'repentance_step_4' => l10n.devPathRepentanceStep4Title,
    'repentance_step_5' => l10n.devPathRepentanceStep5Title,
    'repentance_step_6' => l10n.devPathRepentanceStep6Title,
    'patience_step_1' => l10n.devPathPatienceStep1Title,
    'patience_step_2' => l10n.devPathPatienceStep2Title,
    'patience_step_3' => l10n.devPathPatienceStep3Title,
    'patience_step_4' => l10n.devPathPatienceStep4Title,
    'patience_step_5' => l10n.devPathPatienceStep5Title,
    'patience_step_6' => l10n.devPathPatienceStep6Title,
    _ => stepId,
  };

  String pathStepDescription(String stepId) => switch (stepId) {
    'learn_prayer_step_1' => l10n.devPathLearnPrayerStep1Desc,
    'learn_prayer_step_2' => l10n.devPathLearnPrayerStep2Desc,
    'learn_prayer_step_3' => l10n.devPathLearnPrayerStep3Desc,
    'learn_prayer_step_4' => l10n.devPathLearnPrayerStep4Desc,
    'learn_prayer_step_5' => l10n.devPathLearnPrayerStep5Desc,
    'learn_prayer_step_6' => l10n.devPathLearnPrayerStep6Desc,
    'improve_character_step_1' => l10n.devPathImproveCharacterStep1Desc,
    'improve_character_step_2' => l10n.devPathImproveCharacterStep2Desc,
    'improve_character_step_3' => l10n.devPathImproveCharacterStep3Desc,
    'improve_character_step_4' => l10n.devPathImproveCharacterStep4Desc,
    'improve_character_step_5' => l10n.devPathImproveCharacterStep5Desc,
    'improve_character_step_6' => l10n.devPathImproveCharacterStep6Desc,
    'repentance_step_1' => l10n.devPathRepentanceStep1Desc,
    'repentance_step_2' => l10n.devPathRepentanceStep2Desc,
    'repentance_step_3' => l10n.devPathRepentanceStep3Desc,
    'repentance_step_4' => l10n.devPathRepentanceStep4Desc,
    'repentance_step_5' => l10n.devPathRepentanceStep5Desc,
    'repentance_step_6' => l10n.devPathRepentanceStep6Desc,
    'patience_step_1' => l10n.devPathPatienceStep1Desc,
    'patience_step_2' => l10n.devPathPatienceStep2Desc,
    'patience_step_3' => l10n.devPathPatienceStep3Desc,
    'patience_step_4' => l10n.devPathPatienceStep4Desc,
    'patience_step_5' => l10n.devPathPatienceStep5Desc,
    'patience_step_6' => l10n.devPathPatienceStep6Desc,
    _ => '',
  };

  String practiceTitle(String practiceId) => switch (practiceId) {
    'pause_before_response' => l10n.practicePauseBeforeResponseTitle,
    'observe_impatience_trigger' => l10n.practiceObserveTriggerTitle,
    'choose_calm_action' => l10n.practiceChooseCalmActionTitle,
    _ => practiceId,
  };

  String practiceDescription(String practiceId) => switch (practiceId) {
    'pause_before_response' => l10n.practicePauseBeforeResponseDesc,
    'observe_impatience_trigger' => l10n.practiceObserveTriggerDesc,
    'choose_calm_action' => l10n.practiceChooseCalmActionDesc,
    _ => '',
  };

  String reflectionPrompt(String promptId) => switch (promptId) {
    'patience_aware_1' => l10n.patienceAware1,
    'patience_aware_2' => l10n.patienceAware2,
    'patience_aware_3' => l10n.patienceAware3,
    'patience_aware_4' => l10n.patienceAware4,
    'patience_aware_5' => l10n.patienceAware5,
    'patience_aware_6' => l10n.patienceAware6,
    'patience_daily_day_1' => l10n.patienceDailyDay1,
    'patience_daily_day_2' => l10n.patienceDailyDay2,
    'patience_daily_day_3' => l10n.patienceDailyDay3,
    'patience_daily_day_4' => l10n.patienceDailyDay4,
    'patience_daily_day_5' => l10n.patienceDailyDay5,
    'patience_daily_day_6' => l10n.patienceDailyDay6,
    'patience_daily_day_7' => l10n.patienceDailyDay7,
    'patience_final_1' => l10n.patienceFinal1,
    'patience_final_2' => l10n.patienceFinal2,
    'patience_final_3' => l10n.patienceFinal3,
    'patience_final_4' => l10n.patienceFinal4,
    'patience_final_5' => l10n.patienceFinal5,
    'patience_final_6' => l10n.patienceFinal6,
    'patience_read_focus_1' => l10n.patienceReadFocus1,
    'patience_read_focus_2' => l10n.patienceReadFocus2,
    'patience_read_focus_3' => l10n.patienceReadFocus3,
    'patience_read_focus_4' => l10n.patienceReadFocus4,
    _ => promptId,
  };

  String patienceStageLabel(int stepIndex) => switch (stepIndex) {
    0 => l10n.patienceStageUnderstand,
    1 => l10n.patienceStageAware,
    2 => l10n.patienceStagePractice,
    3 => l10n.patienceStageDaily,
    4 => l10n.patienceStageFinal,
    5 => l10n.patienceStageContinue,
    _ => l10n.patienceStageUnderstand,
  };

  String practiceSuitsFor(String practiceId) => switch (practiceId) {
    'pause_before_response' => l10n.practicePauseSuitsFor,
    'observe_impatience_trigger' => l10n.practiceObserveSuitsFor,
    'choose_calm_action' => l10n.practiceCalmSuitsFor,
    _ => '',
  };

  String practiceWhatToDo(String practiceId) => switch (practiceId) {
    'pause_before_response' => l10n.practicePauseWhatToDo,
    'observe_impatience_trigger' => l10n.practiceObserveWhatToDo,
    'choose_calm_action' => l10n.practiceCalmWhatToDo,
    _ => '',
  };

  String practiceDoesNotMean(String practiceId) => switch (practiceId) {
    'pause_before_response' => l10n.practicePauseDoesNotMean,
    'observe_impatience_trigger' => l10n.practiceObserveDoesNotMean,
    'choose_calm_action' => l10n.practiceCalmDoesNotMean,
    _ => '',
  };

  String relatedChapterDescription(String chapterId) => switch (chapterId) {
    '05-sabr' => l10n.relatedChapterSabrDesc,
    '12-hilm' => l10n.relatedChapterHilmDesc,
    '18-tavakkul' => l10n.relatedChapterTawakkulDesc,
    '19-shukr' => l10n.relatedChapterShukrDesc,
    '20-rizo' => l10n.relatedChapterRizoDesc,
    _ => '',
  };

  List<String> get patienceWhyImportantItems => [
    l10n.patienceWhyImportant1,
    l10n.patienceWhyImportant2,
    l10n.patienceWhyImportant3,
    l10n.patienceWhyImportant4,
    l10n.patienceWhyImportant5,
    l10n.patienceWhyImportant6,
  ];

  List<({String situation, String response})> get patienceLifeExamples => [
    (
      situation: l10n.patienceLifeEx1Situation,
      response: l10n.patienceLifeEx1Response,
    ),
    (
      situation: l10n.patienceLifeEx2Situation,
      response: l10n.patienceLifeEx2Response,
    ),
    (
      situation: l10n.patienceLifeEx3Situation,
      response: l10n.patienceLifeEx3Response,
    ),
    (
      situation: l10n.patienceLifeEx4Situation,
      response: l10n.patienceLifeEx4Response,
    ),
    (
      situation: l10n.patienceLifeEx5Situation,
      response: l10n.patienceLifeEx5Response,
    ),
    (
      situation: l10n.patienceLifeEx6Situation,
      response: l10n.patienceLifeEx6Response,
    ),
    (
      situation: l10n.patienceLifeEx7Situation,
      response: l10n.patienceLifeEx7Response,
    ),
    (
      situation: l10n.patienceLifeEx8Situation,
      response: l10n.patienceLifeEx8Response,
    ),
  ];

  List<({String mistake, String fix})> get patienceCommonMistakes => [
    (mistake: l10n.patienceMistake1, fix: l10n.patienceMistake1Fix),
    (mistake: l10n.patienceMistake2, fix: l10n.patienceMistake2Fix),
    (mistake: l10n.patienceMistake3, fix: l10n.patienceMistake3Fix),
    (mistake: l10n.patienceMistake4, fix: l10n.patienceMistake4Fix),
    (mistake: l10n.patienceMistake5, fix: l10n.patienceMistake5Fix),
    (mistake: l10n.patienceMistake6, fix: l10n.patienceMistake6Fix),
  ];

  String relatedChapterTitle(String chapterId) => switch (chapterId) {
    '19-shukr' => l10n.relatedChapterShukr,
    '18-tavakkul' => l10n.relatedChapterTawakkul,
    '20-rizo' => l10n.relatedChapterRizo,
    '12-hilm' => l10n.relatedChapterHilm,
    '05-sabr' => l10n.relatedChapterSabr,
    _ => chapterId,
  };

  String topicTitle(String topicId) {
    final catalogTitle = _topicsCatalog?.topicById(topicId)?.title;
    if (catalogTitle != null && catalogTitle.isNotEmpty) {
      return catalogTitle;
    }
    return switch (topicId) {
      'develop_patience' => l10n.devTopicSabrTitle,
      _ => goalTitle(topicId),
    };
  }

  String topicDescription(String topicId) {
    final entry = _topicsCatalog?.topicById(topicId);
    if (entry != null) {
      return areaDescription(entry.areaId);
    }
    return switch (topicId) {
      'develop_patience' => l10n.devTopicSabrDesc,
      _ => goalDescription(topicId),
    };
  }

  String areaTopicCount(int count) => l10n.devAreaTopicCount(count);
}
