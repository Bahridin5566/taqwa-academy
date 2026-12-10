import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/core/catalog/learning_catalog.dart';
import 'package:taqwa_academy/features/home/data/continue_learning_service.dart';
import 'package:taqwa_academy/features/learning/data/learning_content_service.dart';
import 'package:taqwa_academy/shared/data/learning_progress_repository.dart';

void main() {
  const locales = ['tg', 'ru', 'en', 'uz'];
  const resourceId = LearningCatalog.prayerCourseResourceId;
  const expectedModuleIds = [
    'introduction_to_prayer',
    'preparation_for_prayer',
    'performing_prayer',
    'mistakes_and_correction',
    'mindfulness_and_consistency',
  ];

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
  });

  group('prayer course content reset 7A', () {
    test(
      'manifest is preparing with five structural modules in four locales',
      () {
        final root = Directory.current.path;
        for (final locale in locales) {
          final manifest =
              jsonDecode(
                    File(
                      '$root/assets/content/$locale/$resourceId/manifest.json',
                    ).readAsStringSync(),
                  )
                  as Map<String, dynamic>;

          expect(manifest['publicationStatus'], 'preparing');
          expect(manifest['authoringStatus'], 'draft');
          expect(manifest['contentReviewStatus'], 'notStarted');
          expect(manifest['religiousReviewStatus'], 'notStarted');
          expect(manifest['translationStatus'], 'notStarted');
          expect(manifest['allowLocaleFallback'], isFalse);

          final groups =
              (manifest['groups'] as List).cast<Map<String, dynamic>>();
          expect(groups.map((g) => g['id']), expectedModuleIds);
          for (final group in groups) {
            expect(group['lessonIds'], isEmpty);
            expect(group['status'], 'draft');
            expect(group['visibility'], 'hidden');
          }
        }
      },
    );

    test('lesson index is empty and lesson bodies removed', () {
      final root = Directory.current.path;
      for (final locale in locales) {
        final base = '$root/assets/content/$locale/$resourceId';
        final index =
            jsonDecode(File('$base/lessons.json').readAsStringSync())
                as Map<String, dynamic>;
        expect(index['lessons'], isEmpty);

        final lessonDir = Directory('$base/lessons');
        if (lessonDir.existsSync()) {
          expect(
            lessonDir
                .listSync()
                .whereType<File>()
                .where((f) => f.path.endsWith('.json'))
                .length,
            0,
          );
        }
        final moduleDir = Directory('$base/modules');
        if (moduleDir.existsSync()) {
          expect(
            moduleDir
                .listSync()
                .whereType<File>()
                .where((f) => f.path.endsWith('.json'))
                .length,
            0,
          );
        }
      }
    });

    test('course template v1 is schema-valid and neutral', () {
      final root = Directory.current.path;
      final templateDir = '$root/docs/templates/course_template_v1';
      final manifest =
          jsonDecode(File('$templateDir/manifest.json').readAsStringSync())
              as Map<String, dynamic>;
      final index =
          jsonDecode(File('$templateDir/lessons.json').readAsStringSync())
              as Map<String, dynamic>;
      final lesson =
          jsonDecode(
                File('$templateDir/lessons/lesson_id.json').readAsStringSync(),
              )
              as Map<String, dynamic>;

      expect(manifest['publicationStatus'], 'preparing');
      expect(index['lessons'], isEmpty);
      expect(lesson['blocks'], isEmpty);
      expect(lesson['title'], '');
    });

    test('one-time progress reset clears prayer course only', () async {
      SharedPreferences.setMockInitialValues({
        'learning_progress_${resourceId}_last_position': 'what_is_prayer',
        'learning_progress_${resourceId}_completed': ['what_is_prayer'],
        'learning_progress_${resourceId}_overall_progress': 0.2,
        'learning_progress_encyclopedia_character_last_position': '01-sidq',
      });
      final repository = LearningProgressRepository();

      await repository.ensurePrayerCourseContentReset();

      final prayer = await repository.getProgress(resourceId);
      final book = await repository.getProgress(
        LearningCatalog.featuredResourceId,
      );

      expect(prayer.lastPositionId, isNull);
      expect(prayer.completedLessonIds, isEmpty);
      expect(prayer.overallProgress, 0);
      expect(book.lastPositionId, '01-sidq');
    });

    test('legacy lesson ids do not crash loader', () async {
      final service = LearningContentService(locale: const Locale('ru'));
      final resource = await service.getResource(resourceId);
      final lessons = await service.getLessons(resourceId);

      expect(resource.isPreparing, isTrue);
      expect(lessons, isEmpty);
      await expectLater(
        service.getContent(resourceId, 'what_is_prayer'),
        throwsA(isA<FlutterError>()),
      );
    });

    test('preparing course is excluded from continue learning', () async {
      final service = LearningContentService(locale: const Locale('ru'));
      final resource = await service.getResource(resourceId);
      expect(resource.isPreparing, isTrue);

      SharedPreferences.setMockInitialValues({
        'learning_progress_${resourceId}_last_position': 'what_is_prayer',
        'learning_progress_${resourceId}_completed': ['what_is_prayer'],
        'learning_progress_${resourceId}_overall_progress': 0.5,
      });

      final continueService = ContinueLearningService(
        contentService: service,
        progressRepository: LearningProgressRepository(),
        resourceId: resourceId,
      );
      final item = await continueService.getCurrentItem();
      expect(item, isNull);
    });
  });
}
