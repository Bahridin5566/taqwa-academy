import 'package:taqwa_academy/core/catalog/learning_catalog.dart';
import 'package:taqwa_academy/core/catalog/learning_resource.dart';
import 'package:taqwa_academy/features/development/data/development_catalog.dart';
import 'package:taqwa_academy/features/development/data/topic_study_repository.dart';
import 'package:taqwa_academy/features/home/data/continue_learning_service.dart';
import 'package:taqwa_academy/features/home/domain/home_content.dart';
import 'package:taqwa_academy/features/learning/data/learning_content_service.dart';
import 'package:taqwa_academy/shared/data/learning_progress_repository.dart';

enum HomeContinueKind { topic, book, course }

class HomeContinueMaterial {
  const HomeContinueMaterial({
    required this.kind,
    required this.id,
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.lastAccessedAt,
    this.lastPositionId,
    this.lastPositionTitle,
  });

  final HomeContinueKind kind;
  final String id;
  final String title;
  final String subtitle;
  final double progress;
  final DateTime lastAccessedAt;
  final String? lastPositionId;
  final String? lastPositionTitle;

  bool get hasProgress => progress > 0 || lastPositionId != null;
}

class HomeContinueService {
  const HomeContinueService({
    required this.contentService,
    required this.progressRepository,
    required this.topicStudyRepository,
  });

  final LearningContentService contentService;
  final LearningProgressRepository progressRepository;
  final TopicStudyRepository topicStudyRepository;

  Future<HomeContinueMaterial?> getLastOpened({
    required String Function(String topicId) topicTitle,
    required String Function(String topicId) topicDescription,
  }) async {
    final candidates = <HomeContinueMaterial>[];

    final topicAccess = topicStudyRepository.lastOpened;
    if (topicAccess != null) {
      candidates.add(
        HomeContinueMaterial(
          kind: HomeContinueKind.topic,
          id: topicAccess.topicId,
          title: topicTitle(topicAccess.topicId),
          subtitle: topicDescription(topicAccess.topicId),
          progress:
              topicStudyRepository.isStudied(topicAccess.topicId) ? 1 : 0.3,
          lastAccessedAt: topicAccess.openedAt,
        ),
      );
    }

    for (final catalogResource in LearningCatalog.availableResources) {
      try {
        final resource = await contentService.getResource(catalogResource.id);
        if (resource.isPreparing) continue;

        final service = ContinueLearningService(
          contentService: contentService,
          progressRepository: progressRepository,
          resourceId: catalogResource.id,
        );
        final item = await service.getCurrentItem();
        if (item == null) continue;

        final progress = await progressRepository.getProgress(
          catalogResource.id,
        );
        if (progress.lastPositionId == null && progress.overallProgress <= 0) {
          continue;
        }

        candidates.add(
          HomeContinueMaterial(
            kind:
                catalogResource.type == LearningResourceType.course
                    ? HomeContinueKind.course
                    : HomeContinueKind.book,
            id: catalogResource.id,
            title: item.title,
            subtitle: item.lastPositionTitle ?? item.title,
            progress: item.overallProgress,
            lastAccessedAt:
                progress.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0),
            lastPositionId: item.lastPositionId,
            lastPositionTitle: item.lastPositionTitle,
          ),
        );
      } catch (_) {
        continue;
      }
    }

    if (candidates.isEmpty) return null;
    candidates.sort((a, b) => b.lastAccessedAt.compareTo(a.lastAccessedAt));
    return candidates.first;
  }
}

class HomeMaterialResolver {
  const HomeMaterialResolver({
    required this.contentService,
    required this.topicTitle,
    required this.topicDescription,
    required this.encyclopediaTitle,
    required this.encyclopediaSubtitle,
    required this.prayerCourseTitle,
    required this.readingTimeLabel,
  });

  final LearningContentService contentService;
  final String Function(String topicId) topicTitle;
  final String Function(String topicId) topicDescription;
  final String encyclopediaTitle;
  final String encyclopediaSubtitle;
  final String prayerCourseTitle;
  final String Function(int minutes) readingTimeLabel;

  Future<ResolvedHomeMaterial?> resolve(HomeMaterialRef ref) async {
    return switch (ref.type) {
      HomeMaterialType.topic => _resolveTopic(ref.id),
      HomeMaterialType.course => _resolveCourse(ref.id),
      HomeMaterialType.book => _resolveBook(ref.id),
    };
  }

  Future<ResolvedHomeMaterial?> _resolveTopic(String id) async {
    final topic = DevelopmentCatalog.topicById(id);
    if (topic == null || !topic.isAvailable) return null;
    return ResolvedHomeMaterial(
      ref: HomeMaterialRef(type: HomeMaterialType.topic, id: id),
      title: topicTitle(id),
      subtitle: topicDescription(id),
      meta: readingTimeLabel(topic.readingTimeMinutes),
    );
  }

  Future<ResolvedHomeMaterial?> _resolveBook(String id) async {
    try {
      final resource = await contentService.getResource(id);
      return ResolvedHomeMaterial(
        ref: HomeMaterialRef(type: HomeMaterialType.book, id: id),
        title: resource.title,
        subtitle: resource.subtitle,
        meta: '',
      );
    } catch (_) {
      return null;
    }
  }

  Future<ResolvedHomeMaterial?> _resolveCourse(String id) async {
    try {
      final resource = await contentService.getResource(id);
      if (resource.isPreparing) return null;
      return ResolvedHomeMaterial(
        ref: HomeMaterialRef(type: HomeMaterialType.course, id: id),
        title: resource.title,
        subtitle: resource.subtitle,
        meta: '',
      );
    } catch (_) {
      return null;
    }
  }
}

class ResolvedHomeMaterial {
  const ResolvedHomeMaterial({
    required this.ref,
    required this.title,
    required this.subtitle,
    required this.meta,
  });

  final HomeMaterialRef ref;
  final String title;
  final String subtitle;
  final String meta;
}
