import 'package:taqwa_academy/features/prayer_times/domain/prayer_period_type.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_schedule_source.dart';

/// A half-open prayer or karaha window: [startInstantUtc, endInstantUtc).
///
/// Displayed HH:mm values match the official calendar boundaries; the stored
/// [endInstantUtc] is exclusive so consecutive periods share the same boundary
/// instant without overlapping.
class PrayerTimeInterval {
  const PrayerTimeInterval({
    required this.type,
    required this.startInstantUtc,
    required this.endInstantUtc,
    required this.source,
    required this.isOfficial,
    this.unavailableReasonKey,
  });

  final PrayerPeriodType type;

  /// Inclusive start of the period.
  final DateTime startInstantUtc;

  /// Exclusive end of the period.
  final DateTime endInstantUtc;
  final PrayerScheduleSource source;
  final bool isOfficial;

  /// When set, UI shows localized unavailable message instead of times.
  final String? unavailableReasonKey;

  bool containsInstantUtc(DateTime instant) {
    final t = instant.toUtc();
    return !t.isBefore(startInstantUtc.toUtc()) &&
        t.isBefore(endInstantUtc.toUtc());
  }

  /// True when [other] begins exactly where this period ends ([start, end) chain).
  bool endsWhere(PrayerTimeInterval other) {
    return endInstantUtc.toUtc().millisecondsSinceEpoch ==
        other.startInstantUtc.toUtc().millisecondsSinceEpoch;
  }

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'startUtcMs': startInstantUtc.toUtc().millisecondsSinceEpoch,
    'endUtcMs': endInstantUtc.toUtc().millisecondsSinceEpoch,
    'source': source.name,
    'isOfficial': isOfficial,
    if (unavailableReasonKey != null)
      'unavailableReasonKey': unavailableReasonKey,
  };

  factory PrayerTimeInterval.fromJson(Map<String, dynamic> json) {
    return PrayerTimeInterval(
      type: PrayerPeriodType.values.byName(json['type'] as String),
      startInstantUtc: DateTime.fromMillisecondsSinceEpoch(
        json['startUtcMs'] as int,
        isUtc: true,
      ),
      endInstantUtc: DateTime.fromMillisecondsSinceEpoch(
        json['endUtcMs'] as int,
        isUtc: true,
      ),
      source: PrayerScheduleSource.values.byName(json['source'] as String),
      isOfficial: json['isOfficial'] as bool? ?? false,
      unavailableReasonKey: json['unavailableReasonKey'] as String?,
    );
  }
}
