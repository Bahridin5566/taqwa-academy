import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/development/data/topics_catalog_service.dart';
import 'package:taqwa_academy/features/ridha_path/data/ridha_path_catalog.dart';
import 'package:taqwa_academy/features/ridha_path/data/ridha_path_knowledge_links.dart';
import 'package:taqwa_academy/features/ridha_path/data/ridha_path_stage_content.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const locales = ['ru', 'tg', 'uz', 'en'];

  test('catalog has five unique ordered stages', () {
    expect(RidhaPathCatalog.stages, hasLength(5));
    expect(
      RidhaPathCatalog.stages.map((stage) => stage.id).toSet(),
      hasLength(5),
    );
    expect(RidhaPathCatalog.byId(RidhaPathCatalog.beginWithAllah)?.emoji, '🌅');
    expect(RidhaPathCatalog.byId(RidhaPathCatalog.keepObligatory)?.emoji, '🕌');
    expect(RidhaPathCatalog.byId(RidhaPathCatalog.leaveGood)?.emoji, '🌱');
  });

  test('all stages have complete content in four locales', () {
    for (final stage in RidhaPathCatalog.stages) {
      final topicIds = RidhaPathKnowledgeLinks.topicIdsByStage[stage.id];
      expect(topicIds, isNotNull, reason: stage.id);

      for (final locale in locales) {
        final content = RidhaPathStageContentCatalog.forStage(
          stageId: stage.id,
          languageCode: locale,
        );
        expect(content, isNotNull, reason: '${stage.id}/$locale');
        expect(content!.mainMessageParagraphs, isNotEmpty);
        expect(content.rememberToday, isNotEmpty);
        expect(content.reflection, isNotEmpty);
        expect(
          content.strengthenKnowledge,
          hasLength(topicIds!.length),
          reason: '${stage.id}/$locale',
        );

        final allText = <String>[
          ...content.mainMessageParagraphs,
          ...content.rememberToday,
          ...content.strengthenKnowledge,
          content.reflection,
        ];
        for (final text in allText) {
          expect(
            text.trim(),
            isNot(matches(RegExp(r'(^|\s)---(\s|$)'))),
            reason: '${stage.id}/$locale: $text',
          );
        }
      }
    }
  });

  test('unknown stage is handled without content', () {
    expect(
      RidhaPathStageContentCatalog.forStage(
        stageId: 'unknown-stage',
        languageCode: 'ru',
      ),
      isNull,
    );
    expect(RidhaPathCatalog.byId('unknown-stage'), isNull);
  });

  test('knowledge link bounds are safe', () {
    expect(
      RidhaPathKnowledgeLinks.topicIdFor(
        stageId: RidhaPathCatalog.beginWithAllah,
        knowledgeIndex: -1,
      ),
      isNull,
    );
    expect(
      RidhaPathKnowledgeLinks.topicIdFor(
        stageId: RidhaPathCatalog.beginWithAllah,
        knowledgeIndex: 999,
      ),
      isNull,
    );
    expect(
      RidhaPathKnowledgeLinks.topicIdFor(
        stageId: 'unknown-stage',
        knowledgeIndex: 0,
      ),
      isNull,
    );
  });

  test('dua knowledge item resolves to the curated dua collection', () {
    expect(
      RidhaPathKnowledgeLinks.duaCollectionIdFor(
        stageId: RidhaPathCatalog.beginWithAllah,
        knowledgeIndex: RidhaPathKnowledgeLinks.beginWithAllahDuasIndex,
      ),
      RidhaPathKnowledgeLinks.beginWithAllahDuasCollectionId,
    );
    expect(
      RidhaPathKnowledgeLinks.topicIdFor(
        stageId: RidhaPathCatalog.beginWithAllah,
        knowledgeIndex: RidhaPathKnowledgeLinks.beginWithAllahDuasIndex,
      ),
      isNull,
    );
    expect(
      RidhaPathKnowledgeLinks.duaCollectionIdFor(
        stageId: RidhaPathCatalog.keepObligatory,
        knowledgeIndex: RidhaPathKnowledgeLinks.beginWithAllahDuasIndex,
      ),
      isNull,
    );
  });

  test('curated dua collection is complete in all four locales', () async {
    const expectedItemIds = [
      'after_sleep_dua',
      'waking_at_night_dua',
      'morning_three_surahs',
      'sayyidul_istighfar',
      'morning_by_allah',
      'morning_dominion_full',
      'seeking_refuge_from_self',
      'morning_evening_afiyah',
      'bismillah_protection',
      'subhanallah_wa_bihamdihi_100',
      'morning_blessings_acknowledgment',
    ];

    for (final locale in locales) {
      final collectionPath =
          'assets/content/$locale/duas/items/'
          'begin_with_allah_duas.json';
      final collection =
          jsonDecode(await rootBundle.loadString(collectionPath))
              as Map<String, dynamic>;

      expect(collection['id'], 'begin_with_allah_duas', reason: locale);
      expect(collection['type'], 'collection', reason: locale);
      expect(collection['status'], 'available', reason: locale);
      expect(collection['notes'], isNotEmpty, reason: locale);
      expect(collection['item_ids'], expectedItemIds, reason: locale);

      for (final itemId in expectedItemIds) {
        final itemPath = 'assets/content/$locale/duas/items/$itemId.json';
        final item =
            jsonDecode(await rootBundle.loadString(itemPath))
                as Map<String, dynamic>;
        expect(item['id'], itemId, reason: '$locale/$itemId');
        expect(item['status'], 'available', reason: '$locale/$itemId');
      }
    }
  });

  test('linked topic availability comes from each locale catalog', () async {
    for (final languageCode in locales) {
      final catalog = TopicsCatalogService(locale: Locale(languageCode));
      await catalog.ensureLoaded();

      final uniqueIds =
          RidhaPathKnowledgeLinks.topicIdsByStage.values
              .expand((ids) => ids)
              .toSet();
      final ready = uniqueIds.where(catalog.hasPublishedContent).toSet();
      final preparing =
          uniqueIds.where((id) => !catalog.hasPublishedContent(id)).toSet();

      expect(ready, hasLength(30), reason: languageCode);
      expect(preparing, hasLength(0), reason: languageCode);
      expect(
        catalog.hasPublishedContent('topic_worship_sincerity'),
        isTrue,
        reason: languageCode,
      );
      expect(
        catalog.hasPublishedContent('topic_worship_intention'),
        isTrue,
        reason: languageCode,
      );
    }
  });
}
