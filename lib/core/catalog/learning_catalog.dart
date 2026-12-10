import 'package:taqwa_academy/core/catalog/app_section.dart';
import 'package:taqwa_academy/core/catalog/learning_resource.dart';

/// Declarative catalog of learning materials.
abstract final class LearningCatalog {
  static const featuredResourceId = 'encyclopedia_character';
  static const prayerCourseResourceId = 'prayer_step_by_step';

  static const all = <LearningResource>[
    LearningResource(
      id: featuredResourceId,
      type: LearningResourceType.book,
      section: AppSection.character,
      status: ResourceStatus.available,
    ),
    LearningResource(
      id: prayerCourseResourceId,
      type: LearningResourceType.course,
      section: AppSection.worship,
      status: ResourceStatus.available,
      allowLocaleFallback: false,
    ),
  ];

  static List<LearningResource> visibleBySection(AppSection section) =>
      all
          .where(
            (resource) =>
                resource.section == section &&
                resource.status == ResourceStatus.available,
          )
          .toList();

  static List<LearningResource> get availableResources =>
      all.where((r) => r.isAvailable).toList();

  static LearningResource? findById(String id) {
    for (final resource in all) {
      if (resource.id == id) return resource;
    }
    return null;
  }
}
