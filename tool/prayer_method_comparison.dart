// Research script for Stage 6C — NOT part of the app.
// Run: dart run tool/prayer_method_comparison.dart
import 'dart:convert';
import 'dart:io';

import 'package:adhan_dart/adhan_dart.dart' as adhan;
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

const tzId = 'Asia/Dushanbe';

const cities = {
  'Dushanbe': (lat: 38.5598, lng: 68.7870),
  'Isfara': (lat: 40.1265, lng: 70.6253),
  'Khujand': (lat: 40.2826, lng: 69.6222),
};

/// Official start times from Islamic Center (shuroiulamo.tj API) / takvim.tj.
/// Isfara & Khujand: takvim-verified offsets from Dushanbe (−9 / −7 min).
/// Oct & Dec 2026 not published by Islamic Center at research date.
final reference = <String, Map<String, Map<String, String>>>{
  '2026-01-15': {
    'Dushanbe': {
      'fajr': '05:58',
      'sunrise': '07:37',
      'dhuhr': '12:40',
      'asr': '15:35',
      'maghrib': '17:36',
      'isha': '19:06',
    },
    'Isfara': {
      'fajr': '05:49',
      'sunrise': '07:28',
      'dhuhr': '12:31',
      'asr': '15:26',
      'maghrib': '17:27',
      'isha': '18:57',
    },
    'Khujand': {
      'fajr': '05:51',
      'sunrise': '07:30',
      'dhuhr': '12:33',
      'asr': '15:28',
      'maghrib': '17:29',
      'isha': '18:59',
    },
  },
  '2026-04-15': {
    'Dushanbe': {
      'fajr': '04:21',
      'sunrise': '05:48',
      'dhuhr': '12:40',
      'asr': '17:05',
      'maghrib': '19:11',
      'isha': '20:41',
    },
    'Isfara': {
      'fajr': '04:12',
      'sunrise': '05:39',
      'dhuhr': '12:31',
      'asr': '16:56',
      'maghrib': '19:02',
      'isha': '20:32',
    },
    'Khujand': {
      'fajr': '04:14',
      'sunrise': '05:41',
      'dhuhr': '12:33',
      'asr': '16:58',
      'maghrib': '19:04',
      'isha': '20:34',
    },
  },
  '2026-07-15': {
    'Dushanbe': {
      'fajr': '03:37',
      'sunrise': '05:09',
      'dhuhr': '12:40',
      'asr': '17:59',
      'maghrib': '19:59',
      'isha': '21:29',
    },
    'Isfara': {
      'fajr': '03:28',
      'sunrise': '05:00',
      'dhuhr': '12:31',
      'asr': '17:50',
      'maghrib': '19:50',
      'isha': '21:20',
    },
    'Khujand': {
      'fajr': '03:30',
      'sunrise': '05:02',
      'dhuhr': '12:33',
      'asr': '17:52',
      'maghrib': '19:52',
      'isha': '21:22',
    },
  },
};

final methods = <String, adhan.CalculationParameters Function()>{
  'MWL': adhan.CalculationMethodParameters.muslimWorldLeague,
  'Umm al-Qura': adhan.CalculationMethodParameters.ummAlQura,
  'Egyptian': adhan.CalculationMethodParameters.egyptian,
  'Karachi': adhan.CalculationMethodParameters.karachi,
  'ISNA': adhan.CalculationMethodParameters.northAmerica,
  'Moonsighting Committee':
      adhan.CalculationMethodParameters.moonsightingCommittee,
  'Dubai': adhan.CalculationMethodParameters.dubai,
  'Kuwait': adhan.CalculationMethodParameters.kuwait,
  'Qatar': adhan.CalculationMethodParameters.qatar,
  'Singapore': adhan.CalculationMethodParameters.singapore,
  'Turkey': adhan.CalculationMethodParameters.turkiye,
  'Tehran': adhan.CalculationMethodParameters.tehran,
  'Algerian': adhan.CalculationMethodParameters.algerian,
  'France': adhan.CalculationMethodParameters.france,
  'Gulf Region': adhan.CalculationMethodParameters.gulfRegion,
  'Indonesian': adhan.CalculationMethodParameters.indonesian,
  'Jafari': adhan.CalculationMethodParameters.jafari,
  'Jordan': adhan.CalculationMethodParameters.jordan,
  'Morocco': adhan.CalculationMethodParameters.morocco,
  'Portugal': adhan.CalculationMethodParameters.portugal,
  'Russia': adhan.CalculationMethodParameters.russia,
  'Tunisia': adhan.CalculationMethodParameters.tunisia,
};

const prayers = ['fajr', 'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha'];

void main() {
  tz_data.initializeTimeZones();
  final location = tz.getLocation(tzId);

  final results = <String, dynamic>{
    'methods': methods.keys.toList(),
    'cities': cities.keys.toList(),
    'dates': reference.keys.toList(),
    'timezone': tzId,
    'settings': {
      'madhab': 'Hanafi',
      'rounding': 'nearest',
      'highLatitudeRule': 'recommended',
      'userAdjustments': 'none',
    },
    'byMethod': <String, dynamic>{},
    'details': <String, dynamic>{},
  };

  for (final methodEntry in methods.entries) {
    final methodName = methodEntry.key;
    final prayerErrors = <String, List<int>>{for (final p in prayers) p: []};
    final signedErrors = <String, List<int>>{for (final p in prayers) p: []};
    final allAbs = <int>[];

    for (final dateEntry in reference.entries) {
      final dateKey = dateEntry.key;
      final parts = dateKey.split('-');
      final y = int.parse(parts[0]);
      final m = int.parse(parts[1]);
      final d = int.parse(parts[2]);
      final calcDate = tz.TZDateTime(location, y, m, d);

      for (final cityEntry in cities.entries) {
        final cityName = cityEntry.key;
        final coords = adhan.Coordinates(
          cityEntry.value.lat,
          cityEntry.value.lng,
        );
        final params = methodEntry.value();
        params.madhab = adhan.Madhab.hanafi;
        params.rounding = adhan.Rounding.nearest;
        params.highLatitudeRule = adhan.HighLatitudeRule.recommended(coords);
        params.adjustments = {
          adhan.Prayer.fajr: 0,
          adhan.Prayer.sunrise: 0,
          adhan.Prayer.dhuhr: 0,
          adhan.Prayer.asr: 0,
          adhan.Prayer.maghrib: 0,
          adhan.Prayer.isha: 0,
        };

        final times = adhan.PrayerTimes(
          date: calcDate,
          coordinates: coords,
          calculationParameters: params,
          precision: false,
        );

        final computed = {
          'fajr': _format(times.fajr, location),
          'sunrise': _format(times.sunrise, location),
          'dhuhr': _format(times.dhuhr, location),
          'asr': _format(times.asr, location),
          'maghrib': _format(times.maghrib, location),
          'isha': _format(times.isha, location),
        };

        final ref = reference[dateKey]![cityName]!;
        final detailKey = '$methodName|$dateKey|$cityName';
        final caseDetail = <String, dynamic>{
          'computed': computed,
          'reference': ref,
        };

        for (final p in prayers) {
          final err = _signedMinutes(computed[p]!, ref[p]!);
          caseDetail['${p}_err'] = err;
          signedErrors[p]!.add(err);
          final abs = err.abs();
          prayerErrors[p]!.add(abs);
          allAbs.add(abs);
        }
        results['details'][detailKey] = caseDetail;
      }
    }

    double avg(List<int> xs) =>
        xs.isEmpty ? 0 : xs.reduce((a, b) => a + b) / xs.length;

    results['byMethod'][methodName] = {
      for (final p in prayers)
        '${p}_avg': double.parse(avg(prayerErrors[p]!).toStringAsFixed(1)),
      for (final p in prayers)
        '${p}_signed_avg': double.parse(
          (signedErrors[p]!.reduce((a, b) => a + b) / signedErrors[p]!.length)
              .toStringAsFixed(1),
        ),
      'overall_avg': double.parse(avg(allAbs).toStringAsFixed(1)),
      'sample_count': allAbs.length,
    };
  }

  results['byCity'] = <String, dynamic>{};
  for (final city in cities.keys) {
    final byCityMethod = <String, dynamic>{};
    for (final methodName in methods.keys) {
      final prayerErrors = <String, List<int>>{for (final p in prayers) p: []};
      final allAbs = <int>[];
      for (final dateKey in reference.keys) {
        final detailKey = '$methodName|$dateKey|$city';
        final detail = results['details'][detailKey] as Map<String, dynamic>;
        for (final p in prayers) {
          final err = (detail['${p}_err'] as int).abs();
          prayerErrors[p]!.add(err);
          allAbs.add(err);
        }
      }
      double avg(List<int> xs) =>
          xs.isEmpty ? 0 : xs.reduce((a, b) => a + b) / xs.length;
      byCityMethod[methodName] = {
        for (final p in prayers)
          '${p}_avg': double.parse(avg(prayerErrors[p]!).toStringAsFixed(1)),
        'overall_avg': double.parse(avg(allAbs).toStringAsFixed(1)),
      };
    }
    results['byCity'][city] = byCityMethod;
  }

  final ranking =
      (results['byMethod'] as Map<String, dynamic>).entries.toList()..sort(
        (a, b) => (a.value['overall_avg'] as double).compareTo(
          b.value['overall_avg'] as double,
        ),
      );

  results['ranking'] = [
    for (var i = 0; i < ranking.length; i++)
      {
        'rank': i + 1,
        'method': ranking[i].key,
        'overall_avg': ranking[i].value['overall_avg'],
      },
  ];

  final outPath = 'tool/prayer_method_comparison_output.json';
  File(
    outPath,
  ).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(results));

  stdout.writeln('=== RANKING ===');
  for (final r in results['ranking'] as List) {
    stdout.writeln('${r['rank']}. ${r['method']}: ${r['overall_avg']} min avg');
  }
  stdout.writeln('\nWritten: $outPath');
}

String _format(DateTime adhanUtc, tz.Location location) {
  final local = tz.TZDateTime.from(adhanUtc.toUtc(), location);
  return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
}

int _signedMinutes(String computed, String reference) {
  return _toMinutes(computed) - _toMinutes(reference);
}

int _toMinutes(String hm) {
  final parts = hm.split(':');
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}
