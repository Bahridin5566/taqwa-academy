class LearningProgress {
  const LearningProgress({
    required this.resourceId,
    required this.completedLessonIds,
    this.lastPositionId,
    this.positionOffset,
    this.startedAt,
    this.updatedAt,
    this.completedAt,
    this.overallProgress = 0,
  });

  final String resourceId;
  final String? lastPositionId;
  final Set<String> completedLessonIds;
  final double? positionOffset;
  final DateTime? startedAt;
  final DateTime? updatedAt;
  final DateTime? completedAt;
  final double overallProgress;

  String? get lastLessonId => lastPositionId;

  double completionFor(Iterable<String> progressLessonIds) {
    final ids = progressLessonIds.toSet();
    if (ids.isEmpty) return 0;
    return completedLessonIds.where(ids.contains).length / ids.length;
  }

  LearningProgress copyWith({
    String? lastPositionId,
    Set<String>? completedLessonIds,
    double? positionOffset,
    DateTime? startedAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    double? overallProgress,
  }) {
    return LearningProgress(
      resourceId: resourceId,
      lastPositionId: lastPositionId ?? this.lastPositionId,
      completedLessonIds: completedLessonIds ?? this.completedLessonIds,
      positionOffset: positionOffset ?? this.positionOffset,
      startedAt: startedAt ?? this.startedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      overallProgress: overallProgress ?? this.overallProgress,
    );
  }
}
