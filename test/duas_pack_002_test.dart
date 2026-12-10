import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  const pack001Ids = [
    'after_wudu',
    'allahumma_antas_salam',
    'la_ilaha_illallah_wahdahu',
  ];

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack002Ids) {
      test('pack002 loads $id for $locale', () async {
        final raw = await rootBundle.loadString(
          'assets/content/$locale/duas/items/$id.json',
        );
        final item = DuaItemContent.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
        expect(item.id, id);
        expect(item.isAvailable, isTrue);
        expect(item.entries, isNotEmpty);
        expect(item.repeat, isNull);

        if (id == 'during_adhan') {
          expect(item.entries.length, 2);
          expect(item.entries.first.isInstruction, isTrue);
          expect(
            item.entries.first.arabic,
            'يُقَالُ مِثْلُ مَا يَقُولُ الْمُؤَذِّنُ',
          );
          expect(item.entries.first.source, isNotEmpty);
          expect(item.entries.first.notes, isNotEmpty);
          expect(item.entries[1].arabic, 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ');
          expect(item.source, isEmpty);
          expect(item.notes, isNull);
        } else {
          expect(item.entries.single.arabic, isNotEmpty);
          expect(item.entries.single.transliteration, isNotEmpty);
          expect(item.entries.single.translation, isNotEmpty);
          expect(item.source, isNotEmpty);
          expect(item.notes, isNotEmpty);
        }
      });
    }
  }

  test('after_adhan excludes extra ending phrase', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_adhan.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(
      item.entries.single.arabic.contains('إِنَّكَ لَا تُخْلِفُ الْمِيعَادَ'),
      isFalse,
    );
  });

  test('breaking_fast excludes iftar dua formula', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/breaking_fast.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(
      item.entries.single.arabic.contains('اللَّهُمَّ لَكَ صُمْتُ'),
      isFalse,
    );
  });

  test('entering_home uses short bismillah only', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/entering_home.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic, 'بِسْمِ اللَّهِ');
    expect(item.entries.single.arabic.contains('وَلَجْنَا'), isFalse);
  });

  test('pack001 cards unchanged', () async {
    for (final id in pack001Ids) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      final item = DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      expect(item.isAvailable, isTrue);
    }
  });

  test('catalog titles updated for pack002 ru', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/catalog.json',
    );
    final catalog = DuasCatalog.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(
      catalog.titleFor('forgot_bismillah'),
      'Если забыл произнести «Бисмиллях»',
    );
    expect(catalog.titleFor('visiting_guests'), 'Дуа гостя за хозяев');
    expect(
      catalog.titleFor('after_meal_treat'),
      'За того, кто накормил и напоил',
    );
  });
}
