import 'package:taqwa_academy/features/prayer_times/data/official/shuroiulamo_response_parser.dart';

import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';

enum OfficialCalendarValidationStatus { valid, invalid }

class OfficialCalendarValidationResult {
  const OfficialCalendarValidationResult({
    required this.status,

    this.errors = const [],
  });

  final OfficialCalendarValidationStatus status;

  final List<String> errors;

  bool get isValid => status == OfficialCalendarValidationStatus.valid;
}

class OfficialCalendarValidator {
  const OfficialCalendarValidator();

  OfficialCalendarValidationResult validate({
    required int year,

    required int month,

    required List<OfficialDayTimes> days,
  }) {
    final errors = <String>[];

    final expectedDays = _daysInMonth(year, month);

    if (days.length != expectedDays) {
      errors.add('expected $expectedDays days, got ${days.length}');
    }

    final seenDates = <String>{};

    for (final day in days) {
      if (day.date.year != year || day.date.month != month) {
        errors.add('date out of month: ${day.date}');
      }

      final key =
          '${day.date.year}-${day.date.month.toString().padLeft(2, '0')}-${day.date.day.toString().padLeft(2, '0')}';

      if (seenDates.contains(key)) {
        errors.add('duplicate date: $key');
      }

      seenDates.add(key);

      for (final prayer in PrayerName.displayOrder) {
        final value = day.times[prayer];

        if (value == null || !_isValidHm(value)) {
          errors.add('missing/invalid $key ${prayer.id}: $value');
        }
      }

      if (!_orderValid(day)) {
        errors.add('invalid prayer order on $key');
      }

      if (!_intervalsValid(day, key, errors)) {
        // errors already appended
      }
    }

    for (var d = 1; d <= expectedDays; d++) {
      final key =
          '$year-${month.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';

      if (!seenDates.contains(key)) {
        errors.add('missing date: $key');
      }
    }

    return OfficialCalendarValidationResult(
      status:
          errors.isEmpty
              ? OfficialCalendarValidationStatus.valid
              : OfficialCalendarValidationStatus.invalid,

      errors: errors,
    );
  }

  bool _intervalsValid(OfficialDayTimes day, String key, List<String> errors) {
    final i = day.intervals;

    final ranges = [
      ('fajr', i.fajr.start, i.fajr.end, false),

      ('dhuhr', i.dhuhr.start, i.dhuhr.end, false),

      ('asr', i.asr.start, i.asr.end, false),

      (
        'pre_maghrib_karaha',
        i.preMaghribKaraha.start,
        i.preMaghribKaraha.end,
        false,
      ),

      ('maghrib', i.maghrib.start, i.maghrib.end, false),

      ('isha', i.isha.start, i.isha.end, true),
    ];

    for (final (name, start, end, allowWrap) in ranges) {
      if (!_isValidHm(start) || !_isValidHm(end)) {
        errors.add('invalid interval $key $name: $start-$end');

        return false;
      }

      if (!allowWrap && _minutes(start) >= _minutes(end)) {
        errors.add('invalid interval range $key $name: $start-$end');

        return false;
      }
    }

    if (_minutes(i.fajr.end) >= _minutes(i.dhuhr.start)) {
      return _fail(key, 'fajr before dhuhr', errors);
    }

    if (_minutes(i.dhuhr.end) >= _minutes(i.asr.start)) {
      return _fail(key, 'dhuhr before asr', errors);
    }

    if (_minutes(i.asr.end) >= _minutes(i.preMaghribKaraha.start)) {
      return _fail(key, 'asr before pre-maghrib karaha', errors);
    }

    if (_minutes(i.preMaghribKaraha.end) >= _minutes(i.maghrib.start)) {
      return _fail(key, 'pre-maghrib karaha before maghrib', errors);
    }

    if (_minutes(i.maghrib.end) >= _minutes(i.isha.start)) {
      return _fail(key, 'maghrib before isha', errors);
    }

    return true;
  }

  bool _fail(String key, String reason, List<String> errors) {
    errors.add('invalid interval order on $key: $reason');

    return false;
  }

  bool _isValidHm(String value) => RegExp(r'^\d{2}:\d{2}$').hasMatch(value);

  bool _orderValid(OfficialDayTimes day) {
    final fajr = _minutes(day.times[PrayerName.fajr]!);

    final sunrise = _minutes(day.times[PrayerName.sunrise]!);

    final dhuhr = _minutes(day.times[PrayerName.dhuhr]!);

    final asr = _minutes(day.times[PrayerName.asr]!);

    final maghrib = _minutes(day.times[PrayerName.maghrib]!);

    final isha = _minutes(day.times[PrayerName.isha]!);

    if (!(fajr < sunrise && sunrise < dhuhr && dhuhr < asr && asr < maghrib)) {
      return false;
    }

    if (isha < maghrib) return true;

    return maghrib < isha;
  }

  int _minutes(String hm) {
    final parts = hm.split(':');

    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  int _daysInMonth(int year, int month) {
    if (month == 12) return 31;

    return DateTime(year, month + 1, 0).day;
  }
}
