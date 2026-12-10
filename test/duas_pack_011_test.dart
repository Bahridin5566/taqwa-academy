import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pack011Ids = [
    'prayer_opening_praise',
    'prayer_opening_purification',
    'ruku_basic_glorification',
    'ruku_sujud_forgiveness',
    'ruku_sujud_holy_lord',
    'rising_from_ruku',
    'standing_abundant_praise',
    'sujud_basic_glorification',
    'sujud_complete_forgiveness',
    'between_prostrations_full',
  ];

  const repeatOneIds = [
    'prayer_opening_praise',
    'prayer_opening_purification',
    'rising_from_ruku',
    'standing_abundant_praise',
    'between_prostrations_full',
  ];

  const repeatThreeIds = [
    'ruku_basic_glorification',
    'sujud_basic_glorification',
  ];

  const repeatNullIds = [
    'ruku_sujud_forgiveness',
    'ruku_sujud_holy_lord',
    'sujud_complete_forgiveness',
  ];

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack011Ids) {
      test('pack011 loads $id for $locale', () async {
        final raw = await rootBundle.loadString(
          'assets/content/$locale/duas/items/$id.json',
        );
        final item = DuaItemContent.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
        expect(item.id, id);
        expect(item.isAvailable, isTrue);
        expect(item.entries.single.arabic, isNotEmpty);
        expect(item.entries.single.translation, isNotEmpty);
        expect(item.source, isNotEmpty);
        expect(item.notes, isNotEmpty);
      });
    }
  }

  test('pack011 repeat values', () async {
    for (final id in repeatOneIds) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      final item = DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      expect(item.repeat, 1, reason: id);
    }
    for (final id in repeatThreeIds) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      final item = DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      expect(item.repeat, 3, reason: id);
    }
    for (final id in repeatNullIds) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      final item = DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      expect(item.repeat, isNull, reason: id);
    }
  });

  test('prayer_opening_praise full text with jadduka', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/prayer_opening_praise.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('وَتَعَالَى جَدُّكَ'), isTrue);
    expect(arabic.contains('وَلَا إِلَهَ غَيْرُكَ'), isTrue);
  });

  test('prayer_opening_purification three requests preserved', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/prayer_opening_purification.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('بَاعِدْ بَيْنِي'), isTrue);
    expect(arabic.contains('نَقِّنِي مِنْ خَطَايَايَ'), isTrue);
    expect(arabic.contains('بِالْمَاءِ وَالثَّلْجِ وَالْبَرَدِ'), isTrue);
  });

  test('ruku and sujud basic glorification use distinct formulas', () async {
    final rukuRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/ruku_basic_glorification.json',
    );
    final sujudRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/sujud_basic_glorification.json',
    );
    final ruku = DuaItemContent.fromJson(
      jsonDecode(rukuRaw) as Map<String, dynamic>,
    );
    final sujud = DuaItemContent.fromJson(
      jsonDecode(sujudRaw) as Map<String, dynamic>,
    );
    expect(ruku.entries.single.arabic.contains('الْعَظِيمِ'), isTrue);
    expect(sujud.entries.single.arabic.contains('الْأَعْلَى'), isTrue);
    expect(ruku.id, isNot(sujud.id));
  });

  test('ruku_sujud_forgiveness preserves rabbana and maghfir', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/ruku_sujud_forgiveness.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('رَبَّنَا'), isTrue);
    expect(arabic.contains('اللَّهُمَّ اغْفِرْ لِي'), isTrue);
  });

  test('ruku_sujud_holy_lord preserves ar-Ruh', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/ruku_sujud_holy_lord.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('سُبُّوحٌ قُدُّوسٌ'), isTrue);
    expect(arabic.contains('وَالرُّوحِ'), isTrue);
  });

  test('rising_from_ruku does not include standing praise response', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/rising_from_ruku.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic, 'سَمِعَ اللَّهُ لِمَنْ حَمِدَهُ');
    expect(arabic.contains('رَبَّنَا وَلَكَ الْحَمْدُ'), isFalse);
  });

  test('standing_abundant_praise distinct from after_eating_abundant_praise', () async {
    final standingRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/standing_abundant_praise.json',
    );
    final eatingRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_eating_abundant_praise.json',
    );
    final standing = DuaItemContent.fromJson(
      jsonDecode(standingRaw) as Map<String, dynamic>,
    );
    final eating = DuaItemContent.fromJson(
      jsonDecode(eatingRaw) as Map<String, dynamic>,
    );
    expect(
      standing.entries.single.arabic.contains('رَبَّنَا وَلَكَ الْحَمْدُ'),
      isTrue,
    );
    expect(standing.id, isNot(eating.id));
    expect(
      standing.entries.single.arabic,
      isNot(eating.entries.single.arabic),
    );
  });

  test('prayer_opening_praise distinct from gathering_expiation', () async {
    final praiseRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/prayer_opening_praise.json',
    );
    final gatheringRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/gathering_expiation.json',
    );
    final praise = DuaItemContent.fromJson(
      jsonDecode(praiseRaw) as Map<String, dynamic>,
    );
    final gathering = DuaItemContent.fromJson(
      jsonDecode(gatheringRaw) as Map<String, dynamic>,
    );
    expect(praise.id, isNot(gathering.id));
    expect(
      praise.entries.single.arabic,
      isNot(gathering.entries.single.arabic),
    );
  });

  test('sujud_complete_forgiveness all sin categories', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/sujud_complete_forgiveness.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('دِقَّهُ وَجِلَّهُ'), isTrue);
    expect(arabic.contains('وَأَوَّلَهُ وَآخِرَهُ'), isTrue);
    expect(arabic.contains('وَعَلَانِيَتَهُ وَسِرَّهُ'), isTrue);
    expect(item.repeat, isNull);
  });

  test('between_prostrations_full five requests in order', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/between_prostrations_full.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('وَاجْبُرْنِي'), isFalse);
    expect(arabic.contains('وَارْفَعْنِي'), isFalse);
    expect(arabic.indexOf('اغْفِرْ لِي'), lessThan(arabic.indexOf('وَارْحَمْنِي')));
    expect(arabic.indexOf('وَارْحَمْنِي'), lessThan(arabic.indexOf('وَعَافِنِي')));
    expect(arabic.indexOf('وَعَافِنِي'), lessThan(arabic.indexOf('وَاهْدِنِي')));
    expect(arabic.indexOf('وَاهْدِنِي'), lessThan(arabic.indexOf('وَارْزُقْنِي')));
  });

  test('pack011 catalog placement in prayer_mosque with dual refs', () async {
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

    for (final id in pack011Ids) {
      expect(sectionFor(id), 'prayer_mosque', reason: id);
    }

    final section = catalog.sections.firstWhere((s) => s.id == 'prayer_mosque');
    final ids = section.items.map((e) => e.id).toList();

    expect(
      ids.indexOf('prayer_opening_praise'),
      greaterThan(ids.indexOf('after_adhan')),
    );
    expect(
      ids.indexOf('four_trials_after_tashahhud'),
      greaterThan(ids.indexOf('between_prostrations_full')),
    );

    expect(
      ids.where((id) => id == 'ruku_sujud_forgiveness').length,
      2,
    );
    expect(
      ids.where((id) => id == 'ruku_sujud_holy_lord').length,
      2,
    );

    expect(
      catalog.titleFor('prayer_opening_praise'),
      'Вступительная дуа намаза',
    );
    expect(
      catalog.titleFor('between_prostrations_full'),
      'Дуа между двумя земными поклонами',
    );
  });

  test('pack011 one physical file per id', () async {
    for (final id in pack011Ids) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      final item = DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      expect(item.id, id);
    }
  });

  test('pack010 sample unchanged', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/morning_by_your_power.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(
      item.entries.single.arabic.contains('وَإِلَيْكَ الْمَصِيرُ'),
      isTrue,
    );
  });
}
