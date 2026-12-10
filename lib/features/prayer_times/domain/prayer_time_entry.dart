import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';

/// A single prayer moment stored as an absolute UTC instant.
class PrayerTimeEntry {
  const PrayerTimeEntry({
    required this.name,
    required this.instantUtc,
    this.officialInstantUtc,
    this.adjustmentMinutes = 0,
  });

  final PrayerName name;

  /// Absolute moment in UTC (`isUtc: true`).
  final DateTime instantUtc;

  /// Official calendar instant before user adjustment, when available.
  final DateTime? officialInstantUtc;

  final int adjustmentMinutes;

  bool get hasOfficialTime => officialInstantUtc != null;

  /// Backward-compatible alias.
  DateTime get time => instantUtc;

  PrayerTimeEntry copyWith({
    PrayerName? name,
    DateTime? instantUtc,
    DateTime? officialInstantUtc,
    int? adjustmentMinutes,
  }) {
    return PrayerTimeEntry(
      name: name ?? this.name,
      instantUtc: instantUtc ?? this.instantUtc,
      officialInstantUtc: officialInstantUtc ?? this.officialInstantUtc,
      adjustmentMinutes: adjustmentMinutes ?? this.adjustmentMinutes,
    );
  }
}
