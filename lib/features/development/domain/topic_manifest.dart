import 'package:taqwa_academy/features/development/domain/development_area.dart';

/// Index entry from `development_topics/index.json`.
class TopicIndexEntry {
  const TopicIndexEntry({
    required this.id,
    required this.areaId,
    required this.title,
    required this.sortOrder,
  });

  final String id;
  final DevelopmentAreaId areaId;
  final String title;
  final int sortOrder;

  factory TopicIndexEntry.fromJson(Map<String, dynamic> json) {
    return TopicIndexEntry(
      id: json['id'] as String,
      areaId: DevelopmentAreaIdX.fromCatalogKey(json['area'] as String),
      title: json['title'] as String,
      sortOrder: json['sortOrder'] as int,
    );
  }
}

/// Per-topic manifest from `development_topics/manifests/{id}.json`.
class TopicManifest {
  const TopicManifest({
    required this.id,
    required this.areaId,
    required this.title,
    required this.authoringStatus,
    required this.publicationStatus,
    this.contentFile,
    this.lessons = const [],
    this.quizzes = const [],
    this.practices = const [],
    this.relatedResourceIds = const [],
  });

  final String id;
  final DevelopmentAreaId areaId;
  final String title;
  final String authoringStatus;
  final String publicationStatus;
  final String? contentFile;
  final List<dynamic> lessons;
  final List<dynamic> quizzes;
  final List<dynamic> practices;
  final List<String> relatedResourceIds;

  bool get isPreparing => publicationStatus == 'preparing';
  bool get hasPublishedContent =>
      publicationStatus == 'published' && contentFile != null;

  factory TopicManifest.fromJson(Map<String, dynamic> json) {
    return TopicManifest(
      id: json['id'] as String,
      areaId: DevelopmentAreaIdX.fromCatalogKey(json['area'] as String),
      title: json['title'] as String,
      authoringStatus: json['authoringStatus'] as String,
      publicationStatus: json['publicationStatus'] as String,
      contentFile: json['contentFile'] as String?,
      lessons: json['lessons'] as List<dynamic>? ?? const [],
      quizzes: json['quizzes'] as List<dynamic>? ?? const [],
      practices: json['practices'] as List<dynamic>? ?? const [],
      relatedResourceIds:
          (json['relatedResourceIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );
  }
}

extension DevelopmentAreaIdX on DevelopmentAreaId {
  String get catalogKey => switch (this) {
    DevelopmentAreaId.faith => 'faith',
    DevelopmentAreaId.worship => 'worship',
    DevelopmentAreaId.heart => 'heart',
    DevelopmentAreaId.character => 'character',
    DevelopmentAreaId.family => 'family',
    DevelopmentAreaId.lifeResponsibility => 'life_responsibility',
  };

  static DevelopmentAreaId fromCatalogKey(String key) => switch (key) {
    'faith' => DevelopmentAreaId.faith,
    'worship' => DevelopmentAreaId.worship,
    'heart' => DevelopmentAreaId.heart,
    'character' => DevelopmentAreaId.character,
    'family' => DevelopmentAreaId.family,
    'life_responsibility' => DevelopmentAreaId.lifeResponsibility,
    _ => DevelopmentAreaId.faith,
  };
}
