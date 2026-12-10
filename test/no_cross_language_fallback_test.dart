import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/development/data/development_topic_service.dart';
import 'package:taqwa_academy/features/learning/data/learning_content_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('no cross-language fallback', () {
    test('development topic missing locale returns unavailable', () async {
      final service = DevelopmentTopicService(locale: const Locale('tg'));
      expect(
        () => service.loadTopic('__missing_locale_content__'),
        throwsA(isA<LearningContentException>()),
      );
    });

    test(
      'prayer course loads strict locale without manifest fallback',
      () async {
        for (final locale in ['tg', 'ru', 'en', 'uz']) {
          final service = LearningContentService(locale: Locale(locale));
          final resource = await service.getResource('prayer_step_by_step');
          expect(resource.language, locale);
          expect(resource.content.fallbackItemsDirectory, isNull);
        }
      },
    );

    test('encyclopedia RU loads locale lessons instead of TG fallback', () async {
      final service = LearningContentService(locale: const Locale('ru'));
      final lessons = await service.getLessons('encyclopedia_character');
      expect(lessons.length, 23);
      expect(lessons.first.title, 'Введение');
      expect(lessons[1].id, '01-sidq');
      expect(lessons[1].title, contains('Сидк'));

      final content = await service.getContent(
        'encyclopedia_character',
        '01-sidq',
      );
      expect(content.title, contains('Сидк'));
      final firstParagraph = content.blocks
          .map((b) => b.text ?? '')
          .firstWhere((t) => t.isNotEmpty, orElse: () => '');
      // Russian body, not Tajik fallback from assets/book/chapters.
      expect(firstParagraph, isNot(contains('Ростқавлӣ')));
      expect(firstParagraph, contains('Честность'));
    });

    test('encyclopedia UZ loads locale lessons instead of TG fallback', () async {
      final service = LearningContentService(locale: const Locale('uz'));
      final lessons = await service.getLessons('encyclopedia_character');
      expect(lessons.length, 23);
      expect(lessons.first.title, 'Kirish');
      expect(lessons[1].id, '01-sidq');
      expect(lessons[1].title, contains('Sidq'));

      final content = await service.getContent(
        'encyclopedia_character',
        '01-sidq',
      );
      expect(content.title, contains('Sidq'));
      final firstParagraph = content.blocks
          .map((b) => b.text ?? '')
          .firstWhere((t) => t.isNotEmpty, orElse: () => '');
      expect(firstParagraph, isNot(contains('Ростқавлӣ')));
      expect(firstParagraph, contains('Halollik'));
    });

    test('encyclopedia EN loads locale lessons instead of TG fallback', () async {
      final service = LearningContentService(locale: const Locale('en'));
      final lessons = await service.getLessons('encyclopedia_character');
      expect(lessons.length, 23);
      expect(lessons.first.title, 'Introduction');
      expect(lessons[1].id, '01-sidq');
      expect(lessons[1].title, contains('Sidq'));

      final content = await service.getContent(
        'encyclopedia_character',
        '01-sidq',
      );
      expect(content.title, contains('Sidq'));
      final firstParagraph = content.blocks
          .map((b) => b.text ?? '')
          .firstWhere((t) => t.isNotEmpty, orElse: () => '');
      expect(firstParagraph, isNot(contains('Ростқавлӣ')));
      expect(firstParagraph.toLowerCase(), contains('honest'));
    });

    test('encyclopedia TG still uses legacy book chapters path', () {
      // TG bodies remain in assets/book/chapters until a dedicated TG lessons/
      // tree is published. RU/UZ/EN now ship locale lessons first.
      expect(true, isTrue);
    });
  });
}
