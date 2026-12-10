import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/core/catalog/app_section.dart';
import 'package:taqwa_academy/core/catalog/learning_resource.dart';
import 'package:taqwa_academy/features/learning/domain/models/learning_content.dart';
import 'package:taqwa_academy/features/learning/domain/models/learning_lesson.dart';
import 'package:taqwa_academy/features/learning/domain/models/learning_progress.dart';

void main() {
  test('LearningResource parses universal manifest fields', () {
    final resource = LearningResource.fromJson({
      'id': 'sample',
      'type': 'textbook',
      'section': 'worship',
      'status': 'available',
      'contentReviewStatus': 'reviewed',
      'fiqhSchool': 'hanafi',
      'estimatedMinutes': 20,
      'allowLocaleFallback': false,
      'title': 'Sample',
      'language': 'tg',
      'cover': {'assetPath': 'assets/sample.webp'},
      'relatedResourceIds': ['related'],
      'content': {'indexFile': 'lessons.json', 'itemsDirectory': 'lessons'},
      'groups': [
        {
          'id': '1',
          'title': 'Part one',
          'lessonIds': ['lesson-1'],
          'sortOrder': 1,
        },
      ],
    });

    expect(resource.type, LearningResourceType.textbook);
    expect(resource.section, AppSection.worship);
    expect(resource.cover.assetPath, 'assets/sample.webp');
    expect(resource.relatedResourceIds, ['related']);
    expect(resource.groups.single.id, '1');
    expect(resource.groups.single.lessonIds, ['lesson-1']);
    expect(resource.contentReviewStatus, ContentReviewStatus.reviewed);
    expect(resource.fiqhSchool, 'hanafi');
    expect(resource.estimatedMinutes, 20);
    expect(resource.allowLocaleFallback, isFalse);
  });

  test('LearningLesson and LearningContent are resource-agnostic', () {
    final lesson = LearningLesson.fromJson({
      'id': 'lesson-1',
      'order': 1,
      'groupId': 'basics',
      'title': 'Lesson',
    }, itemsDirectory: 'lessons');
    final content = LearningContent.fromJson({
      'id': 'lesson-1',
      'title': 'Lesson',
      'blocks': [
        {'type': 'paragraph', 'text': 'Text'},
      ],
    }, resourceId: 'sample');

    expect(lesson.contentPath, 'lessons/lesson-1.json');
    expect(content.resourceId, 'sample');
    expect(content.blocks.single.text, 'Text');
    expect(content.blocks.single.type, ContentBlockType.paragraph);
  });

  test('LearningProgress calculates completion for selected lessons', () {
    const progress = LearningProgress(
      resourceId: 'sample',
      completedLessonIds: {'intro', 'lesson-1'},
    );

    expect(progress.completionFor(['lesson-1', 'lesson-2']), 0.5);
  });
}
