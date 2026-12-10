import 'package:taqwa_academy/features/ridha_path/data/ridha_path_catalog.dart';

/// Topic links for "Strengthen knowledge" items, ordered by list index.
///
/// Keep this mapping independent of localized labels so RU/TG/UZ/EN stay aligned.
abstract final class RidhaPathKnowledgeLinks {
  static const beginWithAllahDuasIndex = 4;
  static const beginWithAllahDuasCollectionId = 'begin_with_allah_duas';

  static const Map<String, List<String>> topicIdsByStage = {
    RidhaPathCatalog.beginWithAllah: [
      'topic_worship_sincerity',
      'topic_worship_intention',
      'topic_worship_fajr',
      'topic_worship_morning_evening_adhkar',
      'topic_faith_dua',
      'topic_heart_tawakkul',
    ],
    RidhaPathCatalog.keepObligatory: [
      'topic_worship_five_daily',
      'topic_worship_small_deeds',
      'topic_character_others_rights',
      'topic_life_keeping_promises',
      'topic_life_trust_accountability',
      'topic_worship_obligatory_optional',
    ],
    RidhaPathCatalog.liveDignified: [
      'topic_life_halal_income',
      'topic_life_diligence',
      'topic_life_balance',
      'topic_life_public_responsibility',
      'topic_life_trust_accountability',
      'topic_life_repaying_debts',
      'topic_family_spouse_rights',
    ],
    RidhaPathCatalog.leaveGood: [
      'topic_life_societal_benefit',
      'topic_life_sadaqah',
      'topic_life_helping_hardship',
      'topic_character_good_akhlaq',
      'topic_worship_sincerity',
      'topic_character_rahma',
      'topic_character_speech_adab',
    ],
    RidhaPathCatalog.returnToAllah: [
      'topic_heart_tawbah',
      'topic_worship_morning_evening_adhkar',
      'topic_heart_shukr',
      'topic_heart_muhasaba',
      'topic_life_redressing_harm',
      'topic_worship_dua_before_sleep',
      'topic_heart_fear_hope',
    ],
  };

  static String? topicIdFor({
    required String stageId,
    required int knowledgeIndex,
  }) {
    if (duaCollectionIdFor(stageId: stageId, knowledgeIndex: knowledgeIndex) !=
        null) {
      return null;
    }
    final ids = topicIdsByStage[stageId];
    if (ids == null || knowledgeIndex < 0 || knowledgeIndex >= ids.length) {
      return null;
    }
    return ids[knowledgeIndex];
  }

  static String? duaCollectionIdFor({
    required String stageId,
    required int knowledgeIndex,
  }) {
    if (stageId == RidhaPathCatalog.beginWithAllah &&
        knowledgeIndex == beginWithAllahDuasIndex) {
      return beginWithAllahDuasCollectionId;
    }
    return null;
  }
}
