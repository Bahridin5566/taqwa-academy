enum LearningLessonType { introduction, lesson, conclusion, moduleSummary }

class LearningLesson {
  const LearningLesson({
    required this.id,
    required this.order,
    required this.title,
    required this.contentPath,
    this.groupId,
    this.subtitle = '',
    this.type = LearningLessonType.lesson,
  });

  final String id;
  final int order;
  final String title;
  final String subtitle;
  final String? groupId;
  final String contentPath;
  final LearningLessonType type;

  bool get countsTowardsProgress => type == LearningLessonType.lesson;

  factory LearningLesson.fromJson(
    Map<String, dynamic> json, {
    required String itemsDirectory,
  }) {
    final id = json['id'] as String;
    return LearningLesson(
      id: id,
      order: json['order'] as int? ?? json['number'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      subtitle:
          json['subtitle'] as String? ?? json['arabicTitle'] as String? ?? '',
      groupId: (json['groupId'] ?? json['partId'])?.toString(),
      contentPath: json['contentPath'] as String? ?? '$itemsDirectory/$id.json',
      type: _lessonTypeFromJson(json['type'] as String?, id),
    );
  }
}

LearningLessonType _lessonTypeFromJson(String? value, String id) {
  if (value == 'introduction' || id == 'intro') {
    return LearningLessonType.introduction;
  }
  if (value == 'conclusion' || id == 'conclusion') {
    return LearningLessonType.conclusion;
  }
  if (value == 'moduleSummary') {
    return LearningLessonType.moduleSummary;
  }
  return LearningLessonType.lesson;
}
