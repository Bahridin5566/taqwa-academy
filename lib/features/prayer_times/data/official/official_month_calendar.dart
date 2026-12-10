import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_calendar_validator.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/shuroiulamo_response_parser.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';

class OfficialMonthCalendar {
  const OfficialMonthCalendar({
    required this.yearMonth,
    required this.fetchedAt,
    required this.sourceUrl,
    required this.baseCity,
    required this.parserVersion,
    required this.checksum,
    required this.validationStatus,
    required this.days,
    this.checkedAt,
  });

  final String yearMonth;
  final DateTime fetchedAt;
  final DateTime? checkedAt;
  final String sourceUrl;
  final String baseCity;
  final String parserVersion;
  final String checksum;
  final OfficialCalendarValidationStatus validationStatus;
  final Map<String, Map<String, String>> days;

  Map<String, dynamic> toJson() => {
    'yearMonth': yearMonth,
    'fetchedAt': fetchedAt.toUtc().toIso8601String(),
    'checkedAt': checkedAt?.toUtc().toIso8601String(),
    'sourceUrl': sourceUrl,
    'baseCity': baseCity,
    'parserVersion': parserVersion,
    'checksum': checksum,
    'validationStatus': validationStatus.name,
    'days': days,
  };

  factory OfficialMonthCalendar.fromJson(Map<String, dynamic> json) {
    return OfficialMonthCalendar(
      yearMonth: json['yearMonth'] as String,
      fetchedAt: DateTime.parse(json['fetchedAt'] as String),
      checkedAt:
          json['checkedAt'] == null
              ? null
              : DateTime.parse(json['checkedAt'] as String),
      sourceUrl: json['sourceUrl'] as String,
      baseCity: json['baseCity'] as String? ?? 'Dushanbe',
      parserVersion: json['parserVersion'] as String,
      checksum: json['checksum'] as String,
      validationStatus: OfficialCalendarValidationStatus.values.byName(
        json['validationStatus'] as String,
      ),
      days: (json['days'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(
          key,
          (value as Map<String, dynamic>).map(
            (k, v) => MapEntry(k, v as String),
          ),
        ),
      ),
    );
  }
}

class OfficialCalendarChecksum {
  static String compute(Map<String, Map<String, String>> days) {
    final sortedKeys = days.keys.toList()..sort();
    final buffer = StringBuffer();
    for (final date in sortedKeys) {
      final prayers = days[date]!;
      final prayerKeys = prayers.keys.toList()..sort();
      for (final prayer in prayerKeys) {
        buffer.writeln('$date|$prayer|${prayers[prayer]}');
      }
    }
    return sha256.convert(utf8.encode(buffer.toString())).toString();
  }
}

OfficialMonthCalendar buildOfficialMonthCalendar({
  required int year,
  required int month,
  required List<OfficialDayTimes> parsedDays,
  required OfficialCalendarValidationResult validation,
  required DateTime fetchedAt,
  required String sourceUrl,
}) {
  final days = <String, Map<String, String>>{};
  for (final day in parsedDays) {
    final key =
        '${day.date.year}-${day.date.month.toString().padLeft(2, '0')}-${day.date.day.toString().padLeft(2, '0')}';
    days[key] = {
      ...day.intervals.toStorageMap(),
      for (final prayer in PrayerName.displayOrder)
        prayer.id: day.times[prayer]!,
    };
  }

  final checksum = OfficialCalendarChecksum.compute(days);
  return OfficialMonthCalendar(
    yearMonth: '$year-${month.toString().padLeft(2, '0')}',
    fetchedAt: fetchedAt,
    sourceUrl: sourceUrl,
    baseCity: 'Dushanbe',
    parserVersion: ShuroiulamoResponseParser.parserVersion,
    checksum: checksum,
    validationStatus: validation.status,
    days: days,
  );
}
