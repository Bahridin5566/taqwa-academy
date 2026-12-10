import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_period_type.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_time_entry.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_time_interval.dart';

class DailyPrayerSchedule {
  const DailyPrayerSchedule({
    required this.date,

    required this.entries,

    this.intervals = const [],
  });

  /// Calendar date in the location timezone (year/month/day only).

  final DateTime date;

  final List<PrayerTimeEntry> entries;

  /// Full day table including karaha periods (may be empty for legacy cache).

  final List<PrayerTimeInterval> intervals;

  PrayerTimeEntry? entryFor(PrayerName name) {
    for (final entry in entries) {
      if (entry.name == name) return entry;
    }

    return null;
  }

  PrayerTimeInterval? intervalForType(PrayerPeriodType type) {
    for (final interval in intervals) {
      if (interval.type == type) return interval;
    }

    return null;
  }

  DateTime instantFor(PrayerName name) => entryFor(name)!.instantUtc;

  /// Backward-compatible alias.

  DateTime timeFor(PrayerName name) => instantFor(name);

  bool get usesOfficialSource => entries.any((e) => e.hasOfficialTime);

  Map<String, dynamic> toJson() => {
    'date': _dateKey(date),

    'entries':
        entries
            .map(
              (e) => {
                'name': e.name.id,

                'timeUtcMs': e.instantUtc.toUtc().millisecondsSinceEpoch,

                if (e.officialInstantUtc != null)
                  'officialTimeUtcMs':
                      e.officialInstantUtc!.toUtc().millisecondsSinceEpoch,

                'adjustmentMinutes': e.adjustmentMinutes,
              },
            )
            .toList(),

    if (intervals.isNotEmpty)
      'intervals': intervals.map((i) => i.toJson()).toList(),
  };

  factory DailyPrayerSchedule.fromJson(Map<String, dynamic> json) {
    final entries =
        (json['entries'] as List<dynamic>).map((raw) {
          final map = raw as Map<String, dynamic>;

          final instant = _parseInstant(map);

          final officialMs = map['officialTimeUtcMs'];

          return PrayerTimeEntry(
            name: PrayerName.fromId(map['name'] as String)!,

            instantUtc: instant,

            officialInstantUtc:
                officialMs is int
                    ? DateTime.fromMillisecondsSinceEpoch(
                      officialMs,

                      isUtc: true,
                    )
                    : null,

            adjustmentMinutes: map['adjustmentMinutes'] as int? ?? 0,
          );
        }).toList();

    final rawIntervals = json['intervals'] as List<dynamic>?;

    final intervals =
        rawIntervals == null
            ? const <PrayerTimeInterval>[]
            : rawIntervals
                .map(
                  (e) => PrayerTimeInterval.fromJson(e as Map<String, dynamic>),
                )
                .toList();

    return DailyPrayerSchedule(
      date: DateTime.parse(json['date'] as String),

      entries: entries,

      intervals: intervals,
    );
  }

  static DateTime _parseInstant(Map<String, dynamic> map) {
    final ms = map['timeUtcMs'];

    if (ms is int) {
      return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
    }

    // Legacy cache: ISO string from older builds.

    final parsed = DateTime.parse(map['time'] as String).toUtc();

    return parsed;
  }

  static String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
