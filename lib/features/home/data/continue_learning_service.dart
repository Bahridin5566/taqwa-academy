import 'package:taqwa_academy/core/catalog/learning_resource.dart';
import 'package:taqwa_academy/core/domain/continue_item.dart';
import 'package:taqwa_academy/features/learning/data/learning_content_service.dart';
import 'package:taqwa_academy/shared/data/learning_progress_repository.dart';

class ContinueLearningService {
  const ContinueLearningService({
    required this.contentService,
    required this.progressRepository,
    required this.resourceId,
  });

  final LearningContentService contentService;
  final LearningProgressRepository progressRepository;
  final String resourceId;

  Future<ContinueItem?> getCurrentItem() async {
    final resource = await contentService.getResource(resourceId);
    if (resource.isPreparing) return null;

    final lessons = await contentService.getLessons(resourceId);
    if (lessons.isEmpty) return null;

    final progress = await progressRepository.getProgress(
      resourceId,
      lessonIds: lessons.map((lesson) => lesson.id),
    );
    if (progress.lastPositionId == null) return null;

    final progressLessons = lessons.where(
      (lesson) => lesson.countsTowardsProgress,
    );
    final lastLesson = await contentService.getLesson(
      resourceId,
      progress.lastPositionId!,
    );

    return ContinueItem(
      type: _continueType(resource.type),
      resourceId: resource.id,
      title: resource.title,
      overallProgress: progress.completionFor(
        progressLessons.map((lesson) => lesson.id),
      ),
      lastPositionId: progress.lastPositionId,
      lastPositionTitle: lastLesson?.title,
    );
  }
}

ContinueItemType _continueType(LearningResourceType type) => switch (type) {
  LearningResourceType.book ||
  LearningResourceType.textbook => ContinueItemType.book,
  LearningResourceType.course => ContinueItemType.course,
  LearningResourceType.guide => ContinueItemType.guide,
  LearningResourceType.duaCollection ||
  LearningResourceType.tool => ContinueItemType.other,
};
