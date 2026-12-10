import 'package:taqwa_academy/core/catalog/app_section.dart';

enum LearningResourceType { book, textbook, course, duaCollection, guide, tool }

enum ResourceStatus { available, comingSoon, hidden, draft }

enum ContentReviewStatus { draft, reviewed, approved }

/// Describes a learning material without navigation knowledge.
class LearningResource {
  const LearningResource({
    required this.id,
    required this.type,
    required this.section,
    required this.status,
    this.title = '',
    this.subtitle = '',
    this.language = 'tg',
    this.cover = const LearningResourceCover(),
    this.relatedResourceIds = const [],
    this.groups = const [],
    this.levels = const [],
    this.content = const LearningResourceContentConfig(),
    this.contentReviewStatus = ContentReviewStatus.draft,
    this.fiqhSchool,
    this.estimatedMinutes,
    this.allowLocaleFallback = true,
    this.authoringStatus = 'draft',
    this.religiousReviewStatus = 'notStarted',
    this.translationStatus = 'notStarted',
    this.publicationStatus = 'published',
  });

  final String id;
  final LearningResourceType type;
  final AppSection section;
  final ResourceStatus status;
  final String title;
  final String subtitle;
  final String language;
  final LearningResourceCover cover;
  final List<String> relatedResourceIds;
  final List<LearningResourceGroup> groups;
  final List<LearningCourseLevel> levels;
  final LearningResourceContentConfig content;
  final ContentReviewStatus contentReviewStatus;
  final String? fiqhSchool;
  final int? estimatedMinutes;
  final bool allowLocaleFallback;
  final String authoringStatus;
  final String religiousReviewStatus;
  final String translationStatus;
  final String publicationStatus;

  bool get isAvailable => status == ResourceStatus.available;

  /// Course or resource whose lesson bodies are not yet published.
  bool get isPreparing => publicationStatus == 'preparing';

  factory LearningResource.fromJson(Map<String, dynamic> json) {
    return LearningResource(
      id: json['id'] as String,
      type: _resourceTypeFromJson(json['type'] as String? ?? 'book'),
      section: _sectionFromJson(json['section'] as String? ?? 'character'),
      status: _statusFromJson(json['status'] as String? ?? 'draft'),
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      language: json['language'] as String? ?? 'tg',
      cover: LearningResourceCover.fromJson(
        json['cover'] as Map<String, dynamic>? ?? const {},
      ),
      relatedResourceIds:
          (json['relatedResourceIds'] as List<dynamic>? ?? [])
              .map((item) => item.toString())
              .toList(),
      groups:
          (json['groups'] as List<dynamic>? ?? [])
              .map(
                (item) => LearningResourceGroup.fromJson(
                  item as Map<String, dynamic>,
                ),
              )
              .toList(),
      levels:
          (json['levels'] as List<dynamic>? ?? [])
              .map(
                (item) =>
                    LearningCourseLevel.fromJson(item as Map<String, dynamic>),
              )
              .toList(),
      content: LearningResourceContentConfig.fromJson(
        json['content'] as Map<String, dynamic>? ?? const {},
      ),
      contentReviewStatus: _contentReviewStatusFromJson(
        json['contentReviewStatus'] as String? ?? 'draft',
      ),
      fiqhSchool: json['fiqhSchool'] as String?,
      estimatedMinutes: json['estimatedMinutes'] as int?,
      allowLocaleFallback: json['allowLocaleFallback'] as bool? ?? true,
      authoringStatus: json['authoringStatus'] as String? ?? 'draft',
      religiousReviewStatus:
          json['religiousReviewStatus'] as String? ?? 'notStarted',
      translationStatus: json['translationStatus'] as String? ?? 'notStarted',
      publicationStatus: json['publicationStatus'] as String? ?? 'published',
    );
  }
}

class LearningResourceCover {
  const LearningResourceCover({
    this.assetPath,
    this.fallbackIcon = 'menu_book',
  });

  final String? assetPath;
  final String fallbackIcon;

  factory LearningResourceCover.fromJson(Map<String, dynamic> json) {
    return LearningResourceCover(
      assetPath: json['assetPath'] as String?,
      fallbackIcon: json['fallbackIcon'] as String? ?? 'menu_book',
    );
  }
}

class LearningCourseLevel {
  const LearningCourseLevel({
    required this.id,
    required this.title,
    this.description = '',
    this.sortOrder = 0,
  });

  final String id;
  final String title;
  final String description;
  final int sortOrder;

  factory LearningCourseLevel.fromJson(Map<String, dynamic> json) {
    return LearningCourseLevel(
      id: json['id'].toString(),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      sortOrder: json['sortOrder'] as int? ?? 0,
    );
  }
}

class LearningResourceGroup {
  const LearningResourceGroup({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.description = '',
    this.lessonIds = const [],
    this.sortOrder = 0,
    this.levelId,
    this.moduleStatus = 'available',
    this.visibility = 'visible',
    this.reviewStatus = 'draft',
    this.estimatedMinutes,
    this.summaryPath,
  });

  final String id;
  final String title;
  final String subtitle;
  final String description;
  final List<String> lessonIds;
  final int sortOrder;
  final String? levelId;
  final String moduleStatus;
  final String visibility;
  final String reviewStatus;
  final int? estimatedMinutes;
  final String? summaryPath;

  bool get isVisibleToUser =>
      visibility != 'hidden' && moduleStatus == 'available';

  factory LearningResourceGroup.fromJson(Map<String, dynamic> json) {
    return LearningResourceGroup(
      id: json['id'].toString(),
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      description: json['description'] as String? ?? '',
      lessonIds:
          (json['lessonIds'] as List<dynamic>? ?? [])
              .map((item) => item.toString())
              .toList(),
      sortOrder: json['sortOrder'] as int? ?? 0,
      levelId: json['levelId'] as String?,
      moduleStatus: json['status'] as String? ?? 'available',
      visibility: json['visibility'] as String? ?? 'visible',
      reviewStatus: json['reviewStatus'] as String? ?? 'draft',
      estimatedMinutes: json['estimatedMinutes'] as int?,
      summaryPath: json['summaryPath'] as String?,
    );
  }
}

class LearningResourceContentConfig {
  const LearningResourceContentConfig({
    this.indexFile = 'lessons.json',
    this.itemsDirectory = 'lessons',
    this.fallbackItemsDirectory,
  });

  final String indexFile;
  final String itemsDirectory;
  final String? fallbackItemsDirectory;

  factory LearningResourceContentConfig.fromJson(Map<String, dynamic> json) {
    return LearningResourceContentConfig(
      indexFile: json['indexFile'] as String? ?? 'lessons.json',
      itemsDirectory: json['itemsDirectory'] as String? ?? 'lessons',
      fallbackItemsDirectory: json['fallbackItemsDirectory'] as String?,
    );
  }
}

LearningResourceType _resourceTypeFromJson(String value) => switch (value) {
  'textbook' => LearningResourceType.textbook,
  'course' => LearningResourceType.course,
  'duaCollection' => LearningResourceType.duaCollection,
  'guide' => LearningResourceType.guide,
  'tool' => LearningResourceType.tool,
  _ => LearningResourceType.book,
};

ResourceStatus _statusFromJson(String value) => switch (value) {
  'available' => ResourceStatus.available,
  'comingSoon' => ResourceStatus.comingSoon,
  'hidden' => ResourceStatus.hidden,
  _ => ResourceStatus.draft,
};

ContentReviewStatus _contentReviewStatusFromJson(String value) =>
    switch (value) {
      'reviewed' => ContentReviewStatus.reviewed,
      'approved' => ContentReviewStatus.approved,
      'notStarted' => ContentReviewStatus.draft,
      _ => ContentReviewStatus.draft,
    };

AppSection _sectionFromJson(String value) => switch (value) {
  'worship' => AppSection.worship,
  'duas' => AppSection.duas,
  'tools' => AppSection.tools,
  _ => AppSection.character,
};
