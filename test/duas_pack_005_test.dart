import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pack005Ids = [
    'travel_dua',
    'return_from_travel',
    'stopping_place',
    'entering_town',
    'travel_uphill_downhill',
    'when_raining',
    'after_rain',
    'strong_wind',
    'distress_dua',
    'anxiety_and_debt',
  ];

  const pack001Sample = 'entering_mosque';

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack005Ids) {
      test('pack005 loads $id for $locale', () async {
        final raw = await rootBundle.loadString(
          'assets/content/$locale/duas/items/$id.json',
        );
        final item = DuaItemContent.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
        expect(item.id, id);
        expect(item.isAvailable, isTrue);
        expect(item.entries, isNotEmpty);
        expect(item.entries.first.arabic, isNotEmpty);
        expect(item.entries.first.transliteration, isNotEmpty);
        expect(item.entries.first.translation, isNotEmpty);

        if (id == 'travel_uphill_downhill') {
          expect(item.entries.length, 2);
          expect(item.entries.first.source, isNotEmpty);
          expect(item.entries.first.notes, isNotEmpty);
          expect(item.source, isEmpty);
          expect(item.notes, isNull);
        } else {
          expect(item.entries.single.arabic, isNotEmpty);
          expect(item.source, isNotEmpty);
          expect(item.notes, isNotEmpty);
        }
      });
    }
  }

  test('travel_dua contains full travel text and three takbir', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/travel_dua.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect('اللَّهُ أَكْبَرُ'.allMatches(arabic).length, 3);
    expect(arabic.contains('سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا'), isTrue);
    expect(arabic.contains('آيِبُونَ'), isFalse);
    expect(item.repeat, 1);
  });

  test('return_from_travel has no fixed repeat', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/return_from_travel.json',
    );
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    expect(decoded.containsKey('repeat'), isFalse);
    final item = DuaItemContent.fromJson(decoded);
    expect(item.repeat, isNull);
  });

  test('stopping_place uses tammati kalimat', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/stopping_place.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(
      item.entries.single.arabic.contains('بِكَلِمَاتِ اللَّهِ التَّامَّاتِ'),
      isTrue,
    );
  });

  test('entering_town keeps qaryati wording', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/entering_town.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic.contains('هَذِهِ الْقَرْيَةِ'), isTrue);
    expect(item.entries.single.arabic.length, greaterThan(200));
  });

  test('travel_uphill_downhill entries order', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/travel_uphill_downhill.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries[0].arabic, 'اللَّهُ أَكْبَرُ');
    expect(item.entries[1].arabic, 'سُبْحَانَ اللَّهِ');
  });

  test('when_raining uses approved formula', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/when_raining.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic, 'اللَّهُمَّ صَيِّبًا نَافِعًا');
    expect(item.entries.single.arabic.contains('هَنِيئًا'), isFalse);
  });

  test('after_rain uses approved formula', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_rain.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(
      item.entries.single.arabic,
      'مُطِرْنَا بِفَضْلِ اللَّهِ وَرَحْمَتِهِ',
    );
  });

  test('strong_wind contains full good and evil request', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/strong_wind.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('خَيْرَهَا'), isTrue);
    expect(arabic.contains('شَرِّهَا'), isTrue);
    expect(arabic.contains('أُرْسِلَتْ بِهِ'), isTrue);
  });

  test('distress_dua is complete with Azim Halim', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/distress_dua.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic.contains('الْعَظِيمُ الْحَلِيمُ'), isTrue);
    expect(item.repeat, isNull);
  });

  test('anxiety_and_debt contains all four pairs', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/anxiety_and_debt.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('الْهَمِّ وَالْحَزَنِ'), isTrue);
    expect(arabic.contains('الْعَجْزِ وَالْكَسَلِ'), isTrue);
    expect(arabic.contains('الْجُبْنِ وَالْبُخْلِ'), isTrue);
    expect(arabic.contains('ضَلَعِ الدَّيْنِ'), isTrue);
    expect(arabic.contains('غَلَبَةِ الرِّجَالِ'), isTrue);
  });

  test('pack005 catalog placement and uniqueness ru', () async {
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

    expect(sectionFor('travel_dua'), 'home_travel');
    expect(sectionFor('return_from_travel'), 'home_travel');
    expect(sectionFor('stopping_place'), 'home_travel');
    expect(sectionFor('entering_town'), 'home_travel');
    expect(sectionFor('travel_uphill_downhill'), 'home_travel');
    expect(sectionFor('when_raining'), 'nature');
    expect(sectionFor('after_rain'), 'nature');
    expect(sectionFor('strong_wind'), 'nature');
    expect(sectionFor('distress_dua'), 'trials');
    expect(sectionFor('anxiety_and_debt'), 'trials');

    final allIds = <String>[];
    for (final section in catalog.sections) {
      if (section.isFavorites) continue;
      allIds.addAll(section.items.map((e) => e.id));
    }
    for (final id in pack005Ids) {
      expect(allIds.where((x) => x == id).length, 1);
    }

    expect(catalog.titleFor('travel_dua'), 'Дуа путешествия');
    expect(catalog.titleFor('when_raining'), 'Когда начинается дождь');
  });

  test('pack001 sample card unchanged', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/$pack001Sample.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.isAvailable, isTrue);
    expect(item.source, 'Хадис, Муслим, № 713');
  });
}
