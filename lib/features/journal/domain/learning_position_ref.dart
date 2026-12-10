import 'package:taqwa_academy/shared/data/learning_progress_repository.dart';

/// Parses stored note position identifiers into resource + lesson ids.
class LearningPositionRef {
  const LearningPositionRef({required this.resourceId, required this.lessonId});

  final String resourceId;
  final String lessonId;

  static LearningPositionRef fromPositionId(String positionId) {
    final separator = positionId.indexOf('::');
    if (separator >= 0) {
      return LearningPositionRef(
        resourceId: positionId.substring(0, separator),
        lessonId: positionId.substring(separator + 2),
      );
    }
    return LearningPositionRef(
      resourceId: LearningProgressRepository.legacyResourceId,
      lessonId: positionId,
    );
  }
}
