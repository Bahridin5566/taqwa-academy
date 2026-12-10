import 'package:taqwa_academy/features/development/domain/development_area.dart';

enum DevelopmentGoalStatus { available, draft, hidden }

class DevelopmentGoal {
  const DevelopmentGoal({
    required this.id,
    required this.areaId,
    required this.recommendedResourceIds,
    required this.recommendedPracticeIds,
    required this.recommendedHabitIds,
    required this.priority,
    required this.status,
    this.localeAvailability = const ['tg', 'ru', 'en', 'uz'],
  });

  final String id;
  final DevelopmentAreaId areaId;
  final List<String> recommendedResourceIds;
  final List<String> recommendedPracticeIds;
  final List<String> recommendedHabitIds;
  final int priority;
  final DevelopmentGoalStatus status;
  final List<String> localeAvailability;

  bool get isVisible => status == DevelopmentGoalStatus.available;
}
