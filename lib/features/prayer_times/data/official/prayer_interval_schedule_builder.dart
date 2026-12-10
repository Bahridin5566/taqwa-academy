import 'package:taqwa_academy/features/prayer_times/domain/daily_prayer_schedule.dart';
import 'package:taqwa_academy/features/prayer_times/domain/karaha_config.dart';
import 'package:taqwa_academy/features/prayer_times/domain/official_day_intervals.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_period_type.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_schedule_source.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_time_adjustments.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_time_entry.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_time_interval.dart';
import 'package:timezone/timezone.dart' as tz;

/// Builds [DailyPrayerSchedule] with full interval table from official or astronomical data.
class PrayerIntervalScheduleBuilder {
  const PrayerIntervalScheduleBuilder();

  DailyPrayerSchedule buildFromOfficialStorage({
    required DateTime date,
    required Map<String, String> dayStorage,
    required int offsetMinutes,
    required String timezoneId,
    required PrayerScheduleSource source,
    PrayerTimeAdjustments adjustments = const PrayerTimeAdjustments(),
  }) {
    final intervalsData = OfficialDayIntervals.fromStorageMap(dayStorage);
    if (intervalsData == null) {
      return _legacyStartsOnly(
        date: date,
        dayStorage: dayStorage,
        offsetMinutes: offsetMinutes,
        timezoneId: timezoneId,
        adjustments: adjustments,
      );
    }
    return _buildOfficialDay(
      date: date,
      data: intervalsData,
      offsetMinutes: offsetMinutes,
      timezoneId: timezoneId,
      source: source,
      adjustments: adjustments,
    );
  }

  DailyPrayerSchedule buildFromWorshipInstants({
    required DateTime date,
    required Map<PrayerName, DateTime> worshipStartsUtc,
    required DateTime nextDayFajrStartUtc,
    required String timezoneId,
    PrayerTimeAdjustments adjustments = const PrayerTimeAdjustments(),
  }) {
    final location = tz.getLocation(timezoneId);
    final intervals = <PrayerTimeInterval>[];

    DateTime adjustedStart(PrayerName name) {
      return worshipStartsUtc[name]!.add(
        Duration(minutes: adjustments.forPrayer(name)),
      );
    }

    final fajrStart = adjustedStart(PrayerName.fajr);
    final sunriseEnd = worshipStartsUtc[PrayerName.sunrise]!;
    intervals.add(
      PrayerTimeInterval(
        type: PrayerPeriodType.fajr,
        startInstantUtc: fajrStart,
        endInstantUtc: sunriseEnd,
        source: PrayerScheduleSource.astronomical,
        isOfficial: false,
      ),
    );

    _addSunriseKaraha(intervals, sunriseEnd, location);

    final dhuhrStart = adjustedStart(PrayerName.dhuhr);
    _addZenithKaraha(intervals, dhuhrStart);

    final asrStart = adjustedStart(PrayerName.asr);
    final maghribStart = adjustedStart(PrayerName.maghrib);
    final ishaStart = adjustedStart(PrayerName.isha);
    final preMaghribStart = maghribStart.subtract(
      Duration(minutes: KarahaConfig.preMaghribKarahaMinutesBeforeMaghrib),
    );

    intervals.add(
      PrayerTimeInterval(
        type: PrayerPeriodType.dhuhr,
        startInstantUtc: dhuhrStart,
        endInstantUtc: asrStart,
        source: PrayerScheduleSource.astronomical,
        isOfficial: false,
      ),
    );
    intervals.add(
      PrayerTimeInterval(
        type: PrayerPeriodType.asr,
        startInstantUtc: asrStart,
        endInstantUtc: preMaghribStart,
        source: PrayerScheduleSource.astronomical,
        isOfficial: false,
      ),
    );
    intervals.add(
      PrayerTimeInterval(
        type: PrayerPeriodType.preMaghribKaraha,
        startInstantUtc: preMaghribStart,
        endInstantUtc: maghribStart,
        source: PrayerScheduleSource.calculated,
        isOfficial: false,
      ),
    );
    intervals.add(
      PrayerTimeInterval(
        type: PrayerPeriodType.maghrib,
        startInstantUtc: maghribStart,
        endInstantUtc: ishaStart,
        source: PrayerScheduleSource.astronomical,
        isOfficial: false,
      ),
    );
    intervals.add(
      PrayerTimeInterval(
        type: PrayerPeriodType.isha,
        startInstantUtc: ishaStart,
        endInstantUtc: nextDayFajrStartUtc.add(
          Duration(minutes: adjustments.fajr),
        ),
        source: PrayerScheduleSource.astronomical,
        isOfficial: false,
      ),
    );

    final ordered = _orderedDisplayIntervals(intervals);
    return DailyPrayerSchedule(
      date: DateTime(date.year, date.month, date.day),
      entries: _entriesFromIntervals(ordered, adjustments),
      intervals: ordered,
    );
  }

  DailyPrayerSchedule _buildOfficialDay({
    required DateTime date,
    required OfficialDayIntervals data,
    required int offsetMinutes,
    required String timezoneId,
    required PrayerScheduleSource source,
    required PrayerTimeAdjustments adjustments,
  }) {
    final location = tz.getLocation(timezoneId);
    final intervals = <PrayerTimeInterval>[];

    PrayerTimeInterval worship({
      required PrayerPeriodType type,
      required PrayerName name,
      required OfficialDayIntervalRange range,
      bool endNextDay = false,
    }) {
      final start = _instantFromHm(
        date: date,
        hm: range.start,
        offsetMinutes: offsetMinutes,
        location: location,
      );
      final endDate =
          endNextDay || _isNextDayEnd(range.start, range.end)
              ? date.add(const Duration(days: 1))
              : date;
      final end = _instantFromHm(
        date: endDate,
        hm: range.end,
        offsetMinutes: offsetMinutes,
        location: location,
      );
      final adj = adjustments.forPrayer(name);
      return PrayerTimeInterval(
        type: type,
        startInstantUtc: start.add(Duration(minutes: adj)),
        endInstantUtc: end.add(Duration(minutes: adj)),
        source: source,
        isOfficial: true,
      );
    }

    final fajr = worship(
      type: PrayerPeriodType.fajr,
      name: PrayerName.fajr,
      range: data.fajr,
    );
    intervals.add(fajr);
    _addSunriseKaraha(intervals, fajr.endInstantUtc, location);

    final dhuhrStart = _instantFromHm(
      date: date,
      hm: data.dhuhr.start,
      offsetMinutes: offsetMinutes,
      location: location,
    ).add(Duration(minutes: adjustments.dhuhr));
    _addZenithKaraha(intervals, dhuhrStart);

    intervals.add(
      worship(
        type: PrayerPeriodType.dhuhr,
        name: PrayerName.dhuhr,
        range: data.dhuhr,
      ),
    );
    intervals.add(
      worship(
        type: PrayerPeriodType.asr,
        name: PrayerName.asr,
        range: data.asr,
      ),
    );
    intervals.add(
      PrayerTimeInterval(
        type: PrayerPeriodType.preMaghribKaraha,
        startInstantUtc: _instantFromHm(
          date: date,
          hm: data.preMaghribKaraha.start,
          offsetMinutes: offsetMinutes,
          location: location,
        ),
        endInstantUtc: _instantFromHm(
          date: date,
          hm: data.preMaghribKaraha.end,
          offsetMinutes: offsetMinutes,
          location: location,
        ),
        source: source,
        isOfficial: true,
      ),
    );
    intervals.add(
      worship(
        type: PrayerPeriodType.maghrib,
        name: PrayerName.maghrib,
        range: data.maghrib,
      ),
    );
    intervals.add(
      worship(
        type: PrayerPeriodType.isha,
        name: PrayerName.isha,
        range: data.isha,
        endNextDay: _isNextDayEnd(data.isha.start, data.isha.end),
      ),
    );

    final ordered = _orderedDisplayIntervals(intervals);
    return DailyPrayerSchedule(
      date: DateTime(date.year, date.month, date.day),
      entries: _entriesFromIntervals(ordered, adjustments),
      intervals: ordered,
    );
  }

  void _addSunriseKaraha(
    List<PrayerTimeInterval> intervals,
    DateTime sunriseInstantUtc,
    tz.Location location,
  ) {
    final start = sunriseInstantUtc;
    final endLocal = tz.TZDateTime.from(
      start,
      location,
    ).add(Duration(minutes: KarahaConfig.sunriseKarahaDurationMinutes));
    intervals.add(
      PrayerTimeInterval(
        type: PrayerPeriodType.sunriseKaraha,
        startInstantUtc: start,
        endInstantUtc: DateTime.fromMillisecondsSinceEpoch(
          endLocal.millisecondsSinceEpoch,
          isUtc: true,
        ),
        source: PrayerScheduleSource.calculated,
        isOfficial: false,
      ),
    );
  }

  void _addZenithKaraha(
    List<PrayerTimeInterval> intervals,
    DateTime dhuhrStartUtc,
  ) {
    final end = dhuhrStartUtc;
    final start = end.subtract(
      Duration(minutes: KarahaConfig.solarZenithKarahaMinutes),
    );
    intervals.add(
      PrayerTimeInterval(
        type: PrayerPeriodType.solarZenithKaraha,
        startInstantUtc: start,
        endInstantUtc: end,
        source: PrayerScheduleSource.calculated,
        isOfficial: false,
      ),
    );
  }

  List<PrayerTimeInterval> _orderedDisplayIntervals(
    List<PrayerTimeInterval> intervals,
  ) {
    final byType = {for (final i in intervals) i.type: i};
    return [
      for (final type in PrayerPeriodType.displayOrder)
        if (byType[type] != null) byType[type]!,
    ];
  }

  List<PrayerTimeEntry> _entriesFromIntervals(
    List<PrayerTimeInterval> intervals,
    PrayerTimeAdjustments adjustments,
  ) {
    final entries = <PrayerTimeEntry>[];
    final fajrInterval = intervals.cast<PrayerTimeInterval?>().firstWhere(
      (i) => i?.type == PrayerPeriodType.fajr,
      orElse: () => null,
    );

    for (final prayer in PrayerName.displayOrder) {
      if (prayer == PrayerName.sunrise) {
        if (fajrInterval != null) {
          entries.add(
            PrayerTimeEntry(
              name: PrayerName.sunrise,
              instantUtc: fajrInterval.endInstantUtc,
              officialInstantUtc:
                  fajrInterval.isOfficial ? fajrInterval.endInstantUtc : null,
            ),
          );
        }
        continue;
      }

      final periodType = switch (prayer) {
        PrayerName.fajr => PrayerPeriodType.fajr,
        PrayerName.dhuhr => PrayerPeriodType.dhuhr,
        PrayerName.asr => PrayerPeriodType.asr,
        PrayerName.maghrib => PrayerPeriodType.maghrib,
        PrayerName.isha => PrayerPeriodType.isha,
        PrayerName.sunrise => null,
      };
      if (periodType == null) continue;

      final interval = intervals.firstWhere((i) => i.type == periodType);
      final adj = adjustments.forPrayer(prayer);
      entries.add(
        PrayerTimeEntry(
          name: prayer,
          instantUtc: interval.startInstantUtc,
          officialInstantUtc:
              interval.isOfficial
                  ? interval.startInstantUtc.subtract(Duration(minutes: adj))
                  : null,
          adjustmentMinutes: adj,
        ),
      );
    }
    return entries;
  }

  DailyPrayerSchedule _legacyStartsOnly({
    required DateTime date,
    required Map<String, String> dayStorage,
    required int offsetMinutes,
    required String timezoneId,
    required PrayerTimeAdjustments adjustments,
  }) {
    final location = tz.getLocation(timezoneId);
    final entries = <PrayerTimeEntry>[];
    for (final prayer in PrayerName.displayOrder) {
      final hm = dayStorage[prayer.id];
      if (hm == null) continue;
      final official = _instantFromHm(
        date: date,
        hm: hm,
        offsetMinutes: offsetMinutes,
        location: location,
      );
      final adj = adjustments.forPrayer(prayer);
      entries.add(
        PrayerTimeEntry(
          name: prayer,
          instantUtc: official.add(Duration(minutes: adj)),
          officialInstantUtc: official,
          adjustmentMinutes: adj,
        ),
      );
    }
    return DailyPrayerSchedule(
      date: DateTime(date.year, date.month, date.day),
      entries: entries,
      intervals: const [],
    );
  }

  bool _isNextDayEnd(String startHm, String endHm) {
    return _hmToMinutes(endHm) <= _hmToMinutes(startHm);
  }

  int _hmToMinutes(String hm) {
    final parts = hm.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  DateTime _instantFromHm({
    required DateTime date,
    required String hm,
    required int offsetMinutes,
    required tz.Location location,
  }) {
    final parts = hm.split(':');
    final local = tz.TZDateTime(
      location,
      date.year,
      date.month,
      date.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    ).add(Duration(minutes: offsetMinutes));

    return DateTime.fromMillisecondsSinceEpoch(
      local.millisecondsSinceEpoch,
      isUtc: true,
    );
  }
}
