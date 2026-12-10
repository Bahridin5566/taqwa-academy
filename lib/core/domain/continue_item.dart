/// Universal model for the "Continue" card on the home screen.
enum ContinueItemType { book, course, lesson, guide, other }

class ContinueItem {
  const ContinueItem({
    required this.type,
    required this.resourceId,
    required this.title,
    required this.overallProgress,
    this.lastPositionId,
    this.lastPositionTitle,
    this.lessonId,
    this.lastAccessedAt,
  });

  final ContinueItemType type;
  final String resourceId;
  final String title;
  final double overallProgress;
  final String? lastPositionId;
  final String? lastPositionTitle;
  final String? lessonId;
  final DateTime? lastAccessedAt;
}
