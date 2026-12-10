import 'package:taqwa_academy/features/development/domain/development_area.dart';

enum DevelopmentTopicStatus { available, comingSoon }

class DevelopmentTopic {
  const DevelopmentTopic({
    required this.id,
    required this.areaId,
    required this.contentFile,
    this.status = DevelopmentTopicStatus.available,
    this.readingTimeMinutes = 25,
    this.encyclopediaChapterId = '05-sabr',
  });

  final String id;
  final DevelopmentAreaId areaId;
  final String contentFile;
  final DevelopmentTopicStatus status;
  final int readingTimeMinutes;
  final String encyclopediaChapterId;

  bool get isAvailable => status == DevelopmentTopicStatus.available;
}
