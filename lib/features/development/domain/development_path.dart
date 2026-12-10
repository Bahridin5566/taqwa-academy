/// Universal stages of a personal development path.
enum DevelopmentPathStepType {
  understand,
  aware,
  practice,
  habit,
  selfCheck,
  continueDevelopment,
}

class DevelopmentPathStep {
  const DevelopmentPathStep({
    required this.id,
    required this.type,
    required this.sortOrder,
    this.resourceId,
    this.positionId,
    this.practiceId,
  });

  final String id;
  final DevelopmentPathStepType type;
  final int sortOrder;
  final String? resourceId;
  final String? positionId;
  final String? practiceId;
}

class DevelopmentPath {
  const DevelopmentPath({required this.goalId, required this.steps});

  final String goalId;
  final List<DevelopmentPathStep> steps;
}
