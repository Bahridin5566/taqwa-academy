/// Six user-facing development directions (maps to broader taxonomy).
enum DevelopmentAreaId {
  faith,
  worship,
  heart,
  character,
  family,
  lifeResponsibility,
}

enum DevelopmentAreaStatus { available, draft, hidden }

class DevelopmentArea {
  const DevelopmentArea({
    required this.id,
    required this.sortOrder,
    this.status = DevelopmentAreaStatus.available,
  });

  final DevelopmentAreaId id;
  final int sortOrder;
  final DevelopmentAreaStatus status;

  bool get isVisible => status == DevelopmentAreaStatus.available;
}
