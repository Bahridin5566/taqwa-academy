import 'package:taqwa_academy/features/development/domain/development_area.dart';

enum DevelopmentPracticeType {
  action,
  reflection,
  checklist,
  observation,
  journal,
  repetition,
  habit,
  service,
  abstinence,
}

enum DevelopmentPracticeStatus { draft, available, hidden }

class DevelopmentPractice {
  const DevelopmentPractice({
    required this.id,
    required this.type,
    required this.areaId,
    required this.status,
  });

  final String id;
  final DevelopmentPracticeType type;
  final DevelopmentAreaId areaId;
  final DevelopmentPracticeStatus status;
}
