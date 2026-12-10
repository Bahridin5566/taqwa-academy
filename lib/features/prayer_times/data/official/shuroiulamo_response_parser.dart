import 'package:taqwa_academy/features/prayer_times/domain/official_day_intervals.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';

/// One day of official Dushanbe schedule (local HH:mm, Asia/Dushanbe).
class OfficialDayTimes {
  const OfficialDayTimes({
    required this.date,
    required this.times,
    required this.intervals,
  });

  final DateTime date;

  /// Prayer start times (backward compatible with parser v1 consumers).
  final Map<PrayerName, String> times;

  /// Full official intervals including karaha before Maghrib.
  final OfficialDayIntervals intervals;
}

class ShuroiulamoParseException implements Exception {
  ShuroiulamoParseException(this.message);
  final String message;

  @override
  String toString() => 'ShuroiulamoParseException: $message';
}

class ShuroiulamoResponseParser {
  const ShuroiulamoResponseParser();

  static const parserVersion = '2';

  List<OfficialDayTimes> parseMonth(String body) {
    final trimmed = body.trim();
    if (trimmed == 'no' || trimmed == 'nono' || trimmed.isEmpty) {
      throw ShuroiulamoParseException('empty or unavailable response');
    }

    final rowPattern = RegExp(
      r'<tr[^>]*>\s*<td[^>]*>([^<]*)</td>\s*'
      r'<td[^>]*>(\d{2}\.\d{2}\.\d{4})</td>\s*'
      r'<td[^>]*>([^<]*)</td>\s*'
      r'<td[^>]*>([^<]*)</td>\s*'
      r'<td[^>]*>([^<]*)</td>\s*'
      r'<td[^>]*>([^<]*)</td>\s*'
      r'<td[^>]*>([^<]*)</td>\s*'
      r'<td[^>]*>([^<]*)</td>\s*'
      r'<td[^>]*>([^<]*)</td>\s*'
      r'</tr>',
      multiLine: true,
      caseSensitive: false,
    );

    final days = <OfficialDayTimes>[];
    for (final match in rowPattern.allMatches(body)) {
      final date = _parseDate(match.group(2)!);
      final bomdod = _splitRange(match.group(4)!);
      final peshin = _splitRange(match.group(5)!);
      final asr = _splitRange(match.group(6)!);
      final preMaghrib = _splitRange(match.group(7)!);
      final shom = _splitRange(match.group(8)!);
      final khuftan = _splitRange(match.group(9)!);

      final intervals = OfficialDayIntervals(
        fajr: OfficialDayIntervalRange(start: bomdod.$1, end: bomdod.$2),
        dhuhr: OfficialDayIntervalRange(start: peshin.$1, end: peshin.$2),
        asr: OfficialDayIntervalRange(start: asr.$1, end: asr.$2),
        preMaghribKaraha: OfficialDayIntervalRange(
          start: preMaghrib.$1,
          end: preMaghrib.$2,
        ),
        maghrib: OfficialDayIntervalRange(start: shom.$1, end: shom.$2),
        isha: OfficialDayIntervalRange(start: khuftan.$1, end: khuftan.$2),
      );

      days.add(
        OfficialDayTimes(
          date: date,
          times: {
            PrayerName.fajr: bomdod.$1,
            PrayerName.sunrise: bomdod.$2,
            PrayerName.dhuhr: peshin.$1,
            PrayerName.asr: asr.$1,
            PrayerName.maghrib: shom.$1,
            PrayerName.isha: khuftan.$1,
          },
          intervals: intervals,
        ),
      );
    }

    if (days.isEmpty) {
      throw ShuroiulamoParseException('no prayer rows parsed');
    }
    return days;
  }

  DateTime _parseDate(String value) {
    final parts = value.split('.');
    return DateTime(
      int.parse(parts[2]),
      int.parse(parts[1]),
      int.parse(parts[0]),
    );
  }

  (String, String) _splitRange(String raw) {
    final parts = raw.split('-').map((s) => s.trim()).toList();
    if (parts.length != 2) {
      throw ShuroiulamoParseException('invalid range: $raw');
    }
    return (parts[0], parts[1]);
  }
}
