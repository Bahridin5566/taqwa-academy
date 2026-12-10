import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pack004Ids = [
    'morning_by_allah',
    'evening_by_allah',
    'sayyidul_istighfar',
    'raditu_billahi',
    'bismillah_protection',
    'morning_evening_afiyah',
    'seeking_refuge_from_self',
    'subhanallah_wa_bihamdihi_100',
    'tahlil_100',
    'morning_beneficial_knowledge',
  ];

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack004Ids) {
      test('pack004 loads $id for $locale', () async {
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
        expect(item.repeat, isA<int>());
      });
    }
  }

  test('morning_by_allah ends with nushur', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/morning_by_allah.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic.endsWith('وَإِلَيْكَ النُّشُورُ'), isTrue);
    expect(item.entries.single.arabic.contains('الْمَصِيرُ'), isFalse);
    expect(item.repeat, 1);
  });

  test('evening_by_allah ends with masir', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/evening_by_allah.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic.endsWith('وَإِلَيْكَ الْمَصِيرُ'), isTrue);
    expect(item.entries.single.arabic.contains('النُّشُورُ'), isFalse);
    expect(item.repeat, 1);
  });

  test('sayyidul_istighfar is complete with double abuu', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/sayyidul_istighfar.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('أَبُوءُ لَكَ بِنِعْمَتِكَ'), isTrue);
    expect(arabic.contains('أَبُوءُ لَكَ بِذَنْبِي'), isTrue);
    expect('أَبُوءُ لَكَ'.allMatches(arabic).length, 2);
    expect(item.source, 'Хадис, аль-Бухари, № 6306');
    expect(item.repeat, 1);
  });

  test('raditu_billahi uses nabiyyan and repeats 3', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/raditu_billahi.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic.contains('نَبِيًّا'), isTrue);
    expect(item.entries.single.arabic.contains('رَسُولًا'), isFalse);
    expect(item.repeat, 3);
  });

  test('bismillah_protection repeats 3', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/bismillah_protection.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.repeat, 3);
  });

  test('morning_evening_afiyah has six-direction protection', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/morning_evening_afiyah.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('اسْتُرْ عَوْرَاتِي'), isTrue);
    expect(arabic.contains('مِنْ بَيْنِ يَدَيَّ'), isTrue);
    expect(arabic.contains('مِنْ خَلْفِي'), isTrue);
    expect(arabic.contains('عَنْ يَمِينِي'), isTrue);
    expect(arabic.contains('عَنْ شِمَالِي'), isTrue);
    expect(arabic.contains('مِنْ فَوْقِي'), isTrue);
    expect(arabic.contains('مِنْ تَحْتِي'), isTrue);
  });

  test('seeking_refuge_from_self keeps shirkihi', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/seeking_refuge_from_self.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic.contains('وَشِرْكِهِ'), isTrue);
    expect(item.entries.single.arabic.contains('وَشَرَكِهِ'), isFalse);
  });

  test('subhanallah_wa_bihamdihi_100 repeats 100', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/subhanallah_wa_bihamdihi_100.json',
    );
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    expect(decoded['repeat'], isA<int>());
    expect(decoded['repeat'], 100);
  });

  test('tahlil_100 is short formula not pack001 long text', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/tahlil_100.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.repeat, 100);
    expect(item.entries.single.arabic.contains('وَحْدَهُ'), isTrue);
    expect(item.entries.single.arabic.contains('لَهُ الْمُلْكُ'), isTrue);

    final pack001Raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/la_ilaha_illallah_wahdahu.json',
    );
    final pack001 = DuaItemContent.fromJson(
      jsonDecode(pack001Raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic, isNot(pack001.entries.single.arabic));
  });

  test('pack004 catalog placement and uniqueness ru', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/catalog.json',
    );
    final catalog = DuasCatalog.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );

    final morningEvening = catalog.sections.firstWhere(
      (s) => s.id == 'morning_evening',
    );
    expect(
      morningEvening.items.take(10).map((e) => e.id).toList(),
      pack004Ids,
    );

    final repentance = catalog.sections.firstWhere((s) => s.id == 'repentance');
    expect(repentance.items.any((e) => e.id == 'sayyidul_istighfar'), isFalse);

    final allIds = <String>[];
    for (final section in catalog.sections) {
      if (section.isFavorites) continue;
      allIds.addAll(section.items.map((e) => e.id));
    }
    for (final id in pack004Ids) {
      expect(allIds.where((x) => x == id).length, 1);
    }

    expect(
      catalog.titleFor('sayyidul_istighfar'),
      'Лучшие слова покаяния',
    );
  });

  test('la_ilaha_illallah_wahdahu from pack001 unchanged', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/la_ilaha_illallah_wahdahu.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.isAvailable, isTrue);
    expect(item.repeat, 1);
    expect(item.entries.single.arabic.length, greaterThan(120));
  });
}
