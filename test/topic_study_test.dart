import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/features/development/data/development_catalog.dart';
import 'package:taqwa_academy/features/development/data/development_topic_service.dart';
import 'package:taqwa_academy/features/development/data/topic_study_repository.dart';
import 'package:taqwa_academy/features/development/data/topics_catalog_service.dart';
import 'package:taqwa_academy/features/development/domain/development_area.dart';
import 'package:taqwa_academy/features/learning/data/learning_content_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Development encyclopedia topics', () {
    late TopicsCatalogService catalog;

    setUp(() async {
      catalog = TopicsCatalogService(locale: const Locale('ru'));
      await catalog.ensureLoaded();
    });

    test('Russian catalog has 236 topics including published sabr', () {
      expect(catalog.topicCount, 236);
      expect(catalog.hasPublishedContent('develop_patience'), isTrue);
    });

    test('sabr topic is under character area in catalog', () {
      final topic = catalog.topicById(DevelopmentCatalog.goalDevelopPatience);
      expect(topic, isNotNull);
      expect(topic!.areaId, DevelopmentAreaId.character);
      expect(topic.title, 'Сабр');
    });

    test('character area lists sabr and preparing topics', () {
      final topics = catalog.topicsForArea(DevelopmentAreaId.character);
      expect(topics.length, 41);
      expect(topics.first.id, DevelopmentCatalog.goalDevelopPatience);
    });

    test('faith area has 25 topics; first is published what_is_iman', () {
      final topics = catalog.topicsForArea(DevelopmentAreaId.faith);
      expect(topics.length, 25);
      expect(topics.first.id, 'topic_faith_what_is_iman');
      expect(catalog.hasPublishedContent(topics.first.id), isTrue);
      expect(catalog.contentFileFor(topics.first.id), 'what_is_iman');
    });
  });

  group('TopicStudyRepository', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('marks and reads studied topic', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = TopicStudyRepository(prefs);
      const topicId = DevelopmentCatalog.goalDevelopPatience;

      expect(repo.isStudied(topicId), isFalse);
      await repo.markStudied(topicId);
      expect(repo.isStudied(topicId), isTrue);
      expect(repo.studiedTopicIds(), [topicId]);

      final repo2 = TopicStudyRepository(prefs);
      expect(repo2.isStudied(topicId), isTrue);
    });
  });

  group('DevelopmentTopicService', () {
    test('loads sabr topic in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('sabr');

      expect(content.title, 'Сабр');
      expect(content.blocks, isNotEmpty);

      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('introduction'));
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test(
      'loads what_is_iman topic in Russian with required sections',
      () async {
        final service = DevelopmentTopicService(locale: const Locale('ru'));
        final content = await service.loadTopic('what_is_iman');

        expect(content.title, 'Что такое иман');
        expect(content.blocks, isNotEmpty);

        final blockTypes = content.blocks.map((b) => b.type.name).toSet();
        expect(blockTypes, contains('introduction'));
        expect(blockTypes, contains('quranEvidence'));
        expect(blockTypes, contains('hadithEvidence'));
        expect(blockTypes, contains('summary'));
      },
    );

    test('loads what_is_iman in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('what_is_iman');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads what_is_ibadah in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('what_is_ibadah');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads what_is_ibadah topic in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('what_is_ibadah');

      expect(content.title, 'Что такое поклонение');
      expect(content.blocks, isNotEmpty);

      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('introduction'));
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads heart_tawbah, heart_purification_need, worship_sincerity in all locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        for (final file in [
          'heart_tawbah',
          'heart_purification_need',
          'worship_sincerity',
        ]) {
          final content = await service.loadTopic(file);
          expect(content.blocks, isNotEmpty);
        }
      }
    });

    test('loads heart_tawbah in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('heart_tawbah');

      expect(content.title, 'Тавба: возвращение к Аллаху');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads six_pillars in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('six_pillars');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads six_pillars in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('six_pillars');

      expect(content.title, 'Шесть столпов имана');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads belief_in_allah in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('belief_in_allah');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads belief_in_allah in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('belief_in_allah');

      expect(content.title, 'Вера в Аллаха');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads tawhid_meaning in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('tawhid_meaning');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads tawhid_meaning in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('tawhid_meaning');

      expect(content.title, 'Единобожие и его значение');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads beautiful_names in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('beautiful_names');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads beautiful_names in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('beautiful_names');

      expect(content.title, 'Прекрасные имена и качества Аллаха');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads angels in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('angels');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads angels in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('angels');

      expect(content.title, 'Вера в ангелов');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads faith_books in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('faith_books');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads faith_books in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('faith_books');

      expect(content.title, 'Вера в Писания Аллаха');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads faith_prophets in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('faith_prophets');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads faith_prophets in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('faith_prophets');

      expect(content.title, 'Вера в пророков и посланников');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads faith_last_day in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('faith_last_day');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads faith_last_day in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('faith_last_day');

      expect(content.title, 'Вера в Последний день');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads faith_qadar in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('faith_qadar');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads faith_qadar in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('faith_qadar');

      expect(content.title, 'Вера в предопределение');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads faith_strengthening in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('faith_strengthening');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads faith_strengthening in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('faith_strengthening');

      expect(content.title, 'Как укреплять иман');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads faith_strength_weakness in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('faith_strength_weakness');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads faith_strength_weakness in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('faith_strength_weakness');

      expect(content.title, 'Почему иман усиливается и ослабевает');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads faith_live_heart_signs in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('faith_live_heart_signs');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads faith_live_heart_signs in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('faith_live_heart_signs');

      expect(content.title, 'Признаки живого сердца и крепкой веры');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads faith_quran_strengthens in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('faith_quran_strengthens');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads faith_quran_strengthens in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('faith_quran_strengthens');

      expect(content.title, 'Как Коран укрепляет веру');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads faith_signs_contemplation in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('faith_signs_contemplation');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads faith_signs_contemplation in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('faith_signs_contemplation');

      expect(content.title, 'Размышление над знамениями Аллаха');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads faith_in_trials in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('faith_in_trials');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads faith_in_trials in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('faith_in_trials');

      expect(content.title, 'Вера во время испытаний');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads sabr in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('sabr');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads sabr in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('sabr');

      expect(content.title, 'Сабр');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads sidq in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('sidq');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads sidq in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('sidq');

      expect(content.title, 'Правдивость');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads hilm in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('hilm');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads hilm in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('hilm');

      expect(content.title, 'Мягкость');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads haya in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('haya');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads haya in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('haya');

      expect(content.title, 'Скромность');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads tawadu in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('tawadu');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads tawadu in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('tawadu');

      expect(content.title, 'Смирение');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads rahma in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('rahma');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads rahma in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('rahma');

      expect(content.title, 'Милосердие');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads adl in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('adl');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads adl in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('adl');

      expect(content.title, 'Справедливость');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads keeping_promise in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('keeping_promise');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads keeping_promise in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('keeping_promise');

      expect(content.title, 'Верность обещанию');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads reliability in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('reliability');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads reliability in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('reliability');

      expect(content.title, 'Надёжность');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads generosity in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('generosity');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads generosity in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('generosity');

      expect(content.title, 'Щедрость');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads courage in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('courage');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads courage in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('courage');

      expect(content.title, 'Мужество');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads chastity in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('chastity');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads chastity in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('chastity');

      expect(content.title, 'Целомудрие');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads modesty in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('modesty');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads modesty in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('modesty');

      expect(content.title, 'Стыдливость');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads forgiveness in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('forgiveness');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads forgiveness in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('forgiveness');

      expect(content.title, 'Прощение');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads gratitude_people in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('gratitude_people');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads gratitude_people in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('gratitude_people');

      expect(content.title, 'Благодарность людям');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads anger_management in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('anger_management');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads anger_management in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('anger_management');

      expect(content.title, 'Управление гневом');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads rudeness in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('rudeness');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads rudeness in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('rudeness');

      expect(content.title, 'Грубость');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads lying in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('lying');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads lying in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('lying');

      expect(content.title, 'Ложь');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads gossip in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('gossip');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads gossip in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('gossip');

      expect(content.title, 'Сплетни');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads slander in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('slander');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads slander in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('slander');

      expect(content.title, 'Клевета');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads mockery in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('mockery');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads mockery in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('mockery');

      expect(content.title, 'Насмешки');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads schadenfreude in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('schadenfreude');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads schadenfreude in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('schadenfreude');

      expect(content.title, 'Злорадство');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads suspicion in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('suspicion');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads suspicion in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('suspicion');

      expect(content.title, 'Подозрительность');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads resentment in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('resentment');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads resentment in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('resentment');

      expect(content.title, 'Обидчивость');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads stubbornness in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('stubbornness');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads stubbornness in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('stubbornness');

      expect(content.title, 'Упрямство');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads haste in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('haste');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads haste in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('haste');

      expect(content.title, 'Поспешность');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads idle_talk in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('idle_talk');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads idle_talk in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('idle_talk');

      expect(content.title, 'Пустословие');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads hypocrisy in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('hypocrisy');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads hypocrisy in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('hypocrisy');

      expect(content.title, 'Двуличие');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads injustice in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('injustice');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads injustice in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('injustice');

      expect(content.title, 'Несправедливость');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads ingratitude in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('ingratitude');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads ingratitude in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('ingratitude');

      expect(content.title, 'Неблагодарность');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads speech_adab in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('speech_adab');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads speech_adab in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('speech_adab');

      expect(content.title, 'Адаб разговора');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads listening in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('listening');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads listening in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('listening');

      expect(content.title, 'Умение слушать');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads giving_advice in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('giving_advice');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads giving_advice in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('giving_advice');

      expect(content.title, 'Как давать совет');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads accepting_criticism in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('accepting_criticism');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads accepting_criticism in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('accepting_criticism');

      expect(content.title, 'Как принимать критику');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads admitting_mistakes in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('admitting_mistakes');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads admitting_mistakes in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('admitting_mistakes');

      expect(content.title, 'Как признавать ошибки');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads conflict in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('conflict');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads conflict in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('conflict');

      expect(content.title, 'Поведение при конфликте');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads respect_elders in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('respect_elders');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads respect_elders in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('respect_elders');

      expect(content.title, 'Уважение к старшим');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads husnuz_zan in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('husnuz_zan');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads husnuz_zan in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('husnuz_zan');

      expect(content.title, 'Хорошее мнение о людях');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads others_rights in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('others_rights');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads others_rights in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('others_rights');

      expect(content.title, 'Соблюдение чужих прав');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('loads character_online in all catalog locales', () async {
      for (final code in ['ru', 'tg', 'uz', 'en']) {
        final service = DevelopmentTopicService(locale: Locale(code));
        final content = await service.loadTopic('character_online');
        expect(content.blocks, isNotEmpty);
      }
    });

    test('loads character_online in Russian with required sections', () async {
      final service = DevelopmentTopicService(locale: const Locale('ru'));
      final content = await service.loadTopic('character_online');

      expect(content.title, 'Исламский характер в интернете');
      final blockTypes = content.blocks.map((b) => b.type.name).toSet();
      expect(blockTypes, contains('quranEvidence'));
      expect(blockTypes, contains('hadithEvidence'));
      expect(blockTypes, contains('summary'));
    });

    test('does not fall back when locale file is missing', () async {
      final service = DevelopmentTopicService(locale: const Locale('en'));
      expect(
        () => service.loadTopic('__missing_locale_content__'),
        throwsA(
          isA<LearningContentException>().having(
            (e) => e.error,
            'error',
            LearningContentError.unavailable,
          ),
        ),
      );
    });
  });
}
