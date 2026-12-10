import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/standards_test_helpers.dart';

void main() {
  const locales = contentLocales;

  group('home.json locale consistency', () {
    test('prayer ids and names are aligned across locales', () {
      final root = projectRoot();
      final byLocale = <String, Map<String, dynamic>>{};
      for (final locale in locales) {
        final file = File('$root/assets/content/$locale/home/home.json');
        expect(file.existsSync(), isTrue, reason: locale);
        byLocale[locale] =
            jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      }

      final referencePrayers =
          ((byLocale['tg']!['prayerCard'] as Map)['prayers'] as List)
              .map((p) => (p as Map)['id'] as String)
              .toList();

      const expectedNames = {
        'tg': ['Бомдод', 'Пешин', 'Аср', 'Шом', 'Хуфтан'],
        'ru': ['Фаджр', 'Зухр', 'Аср', 'Магриб', 'Иша'],
        'en': ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'],
        'uz': ['Bomdod', 'Peshin', 'Asr', 'Shom', 'Xufton'],
      };

      for (final locale in locales) {
        final prayers =
            ((byLocale[locale]!['prayerCard'] as Map)['prayers'] as List)
                .map((p) => Map<String, dynamic>.from(p as Map))
                .toList();
        expect(
          prayers.map((p) => p['id']).toList(),
          referencePrayers,
          reason: locale,
        );
        expect(
          prayers.map((p) => p['name']).toList(),
          expectedNames[locale],
          reason: locale,
        );
        for (final prayer in prayers) {
          expect((prayer['name'] as String).trim(), isNotEmpty);
        }
      }
    });
  });

  group('prayer_step_by_step locale consistency', () {
    test('lesson index is empty and synchronized across locales', () {
      final root = projectRoot();
      final lessonIdsByLocale = <String, List<String>>{};

      for (final locale in locales) {
        final index =
            jsonDecode(
                  File(
                    '$root/assets/content/$locale/prayer_step_by_step/lessons.json',
                  ).readAsStringSync(),
                )
                as Map<String, dynamic>;
        lessonIdsByLocale[locale] =
            (index['lessons'] as List)
                .map((l) => (l as Map)['id'] as String)
                .toList();
      }

      expect(lessonIdsByLocale['tg'], isEmpty);
      for (final locale in locales) {
        expect(
          lessonIdsByLocale[locale],
          lessonIdsByLocale['tg'],
          reason: locale,
        );
      }
    });
  });
}
