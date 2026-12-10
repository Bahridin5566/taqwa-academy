import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pack003Ids = [
    'before_sleep',
    'waking_up',
    'sleep_surrender',
    'after_bad_dream',
    'entering_toilet',
    'leaving_toilet',
    'before_intimacy',
    'new_clothes',
    'dua_for_new_clothes',
    'wearing_clothes',
  ];

  const pack001Ids = [
    'after_wudu',
    'allahumma_antas_salam',
    'la_ilaha_illallah_wahdahu',
  ];

  const pack002Ids = [
    'entering_mosque',
    'leaving_mosque',
    'during_adhan',
    'after_adhan',
    'forgot_bismillah',
    'breaking_fast',
    'visiting_guests',
    'after_meal_treat',
    'leaving_home',
    'entering_home',
  ];

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack003Ids) {
      test('pack003 loads $id for $locale', () async {
        final raw = await rootBundle.loadString(
          'assets/content/$locale/duas/items/$id.json',
        );
        final item = DuaItemContent.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
        expect(item.id, id);
        expect(item.isAvailable, isTrue);
        expect(item.entries.single.arabic, isNotEmpty);
        expect(item.entries.single.transliteration, isNotEmpty);
        expect(item.entries.single.translation, isNotEmpty);
        expect(item.source, isNotEmpty);
        expect(item.notes, isNotEmpty);

        if (id == 'after_bad_dream') {
          expect(item.repeat, 3);
        } else {
          expect(item.repeat, isNull);
        }
      });
    }
  }

  test('before_sleep keeps amutu wa ahya order', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/before_sleep.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('أَمُوتُ وَأَحْيَا'), isTrue);
    expect(arabic.indexOf('أَمُوتُ'), lessThan(arabic.indexOf('أَحْيَا')));
    expect(arabic.contains('أَحْيَا وَأَمُوتُ'), isFalse);
  });

  test('sleep_surrender uses nabiyyika not rasulika', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/sleep_surrender.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic.contains('وَبِنَبِيِّكَ'), isTrue);
    expect(item.entries.single.arabic.contains('وَبِرَسُولِكَ'), isFalse);
  });

  test('entering_toilet has no bismillah prefix', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/entering_toilet.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic.contains('بِسْمِ اللَّهِ'), isFalse);
  });

  test('leaving_toilet contains only ghufranak', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/leaving_toilet.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic, 'غُفْرَانَكَ');
    expect(item.entries.single.arabic.contains('الْحَمْدُ لِلَّهِ'), isFalse);
  });

  test('before_intimacy uses jannibna plural form', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/before_intimacy.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic.contains('جَنِّبْنَا'), isTrue);
    expect(item.entries.single.arabic.contains('جَنِّبْنِي'), isFalse);
  });

  test('dua_for_new_clothes source is companions report', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/dua_for_new_clothes.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.source.startsWith('Сообщение от сподвижников'), isTrue);
    expect(item.source.contains('Пророк'), isFalse);
  });

  test('pack003 catalog placement ru', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/catalog.json',
    );
    final catalog = DuasCatalog.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );

    String? sectionFor(String itemId) {
      for (final section in catalog.sections) {
        if (section.items.any((item) => item.id == itemId)) {
          return section.id;
        }
      }
      return null;
    }

    expect(sectionFor('before_sleep'), 'before_sleep');
    expect(sectionFor('sleep_surrender'), 'before_sleep');
    expect(sectionFor('after_bad_dream'), 'before_sleep');
    expect(sectionFor('waking_up'), 'after_waking');
    expect(sectionFor('entering_toilet'), 'daily_purity');
    expect(sectionFor('leaving_toilet'), 'daily_purity');
    expect(sectionFor('before_intimacy'), 'family');
    expect(sectionFor('new_clothes'), 'clothing');
    expect(sectionFor('dua_for_new_clothes'), 'clothing');
    expect(sectionFor('wearing_clothes'), 'clothing');
    expect(catalog.titleFor('before_sleep'), 'Перед сном');
  });

  test('pack001 and pack002 cards unchanged', () async {
    for (final id in [...pack001Ids, ...pack002Ids]) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      final item = DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      expect(item.isAvailable, isTrue);
    }
  });
}
