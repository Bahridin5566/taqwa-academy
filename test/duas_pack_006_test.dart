import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pack006Ids = [
    'pain_in_body',
    'healing_sick',
    'visiting_sick_seven_times',
    'visiting_sick_encouragement',
    'ruqyah_for_illness',
    'sneezing_etiquette',
    'anger_refuge',
    'calamity_dua',
    'condolence_words',
    'general_world_hereafter_good',
  ];

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack006Ids) {
      test('pack006 loads $id for $locale', () async {
        final raw = await rootBundle.loadString(
          'assets/content/$locale/duas/items/$id.json',
        );
        final item = DuaItemContent.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
        expect(item.id, id);
        expect(item.isAvailable, isTrue);
        expect(item.entries, isNotEmpty);

        if (id == 'pain_in_body') {
          expect(item.entries.length, 2);
          expect(item.entries[0].repeat, 3);
          expect(item.entries[1].repeat, 7);
          expect(item.source, isEmpty);
        } else if (id == 'sneezing_etiquette') {
          expect(item.entries.length, 3);
          expect(item.entries[0].arabic, 'الْحَمْدُ لِلَّهِ');
          expect(item.entries[1].arabic, 'يَرْحَمُكَ اللَّهُ');
          expect(item.entries[2].arabic, 'يَهْدِيكُمُ اللَّهُ وَيُصْلِحُ بَالَكُمْ');
        } else {
          expect(item.entries.single.arabic, isNotEmpty);
          expect(item.source, isNotEmpty);
          expect(item.notes, isNotEmpty);
        }
      });
    }
  }

  test('pain_in_body entry order and repeats', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/pain_in_body.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries[0].arabic, 'بِسْمِ اللَّهِ');
    expect(item.entries[1].arabic.contains('أَعُوذُ بِاللَّهِ'), isTrue);
    expect(item.entries[0].repeat, 3);
    expect(item.entries[1].repeat, 7);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    expect(decoded.containsKey('repeat'), isFalse);
  });

  test('healing_sick full text preserved', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/healing_sick.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic.contains('اشْفِ وَأَنْتَ الشَّافِي'), isTrue);
    expect(
      item.entries.single.arabic.contains('شِفَاءً لَا يُغَادِرُ سَقَمًا'),
      isTrue,
    );
    expect(item.repeat, isNull);
  });

  test('visiting_sick_seven_times repeat is 7', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/visiting_sick_seven_times.json',
    );
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    expect(decoded['repeat'], 7);
    final item = DuaItemContent.fromJson(decoded);
    expect(item.entries.single.arabic.contains('أَنْ يَشْفِيَكَ'), isTrue);
    expect(item.entries.single.arabic.contains('أَنْ يَشْفِيَنِي'), isFalse);
  });

  test('visiting_sick_encouragement formula', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/visiting_sick_encouragement.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic, 'لَا بَأْسَ، طَهُورٌ إِنْ شَاءَ اللَّهُ');
  });

  test('ruqyah_for_illness has arqik twice', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/ruqyah_for_illness.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect('بِاسْمِ اللَّهِ أَرْقِيكَ'.allMatches(item.entries.single.arabic).length, 2);
  });

  test('calamity_dua includes istirja and follow-up dua', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/calamity_dua.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('إِنَّا لِلَّهِ وَإِنَّا إِلَيْهِ رَاجِعُونَ'), isTrue);
    expect(arabic.contains('وَأَخْلِفْ لِي خَيْرًا مِنْهَا'), isTrue);
  });

  test('condolence_words distinct from calamity_dua', () async {
    final condolenceRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/condolence_words.json',
    );
    final calamityRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/calamity_dua.json',
    );
    final condolence = DuaItemContent.fromJson(
      jsonDecode(condolenceRaw) as Map<String, dynamic>,
    );
    final calamity = DuaItemContent.fromJson(
      jsonDecode(calamityRaw) as Map<String, dynamic>,
    );
    expect(condolence.entries.single.arabic, isNot(calamity.entries.single.arabic));
    expect(condolence.entries.single.arabic.contains('فَلْتَصْبِرْ'), isTrue);
  });

  test('anger_refuge has no extra additions', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/anger_refuge.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(
      item.entries.single.arabic,
      'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ',
    );
    expect(item.repeat, isNull);
  });

  test('general_world_hereafter_good is general dua', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/general_world_hereafter_good.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.source.contains('2:201'), isTrue);
    expect(item.notes!.contains('хаджа'), isFalse);
  });

  test('pack006 catalog placement and uniqueness ru', () async {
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

    List<String> sectionsFor(String itemId) {
      return catalog.sections
          .where((s) => s.items.any((item) => item.id == itemId))
          .map((s) => s.id)
          .toList();
    }

    expect(sectionFor('pain_in_body'), 'illness_healing');
    expect(sectionFor('healing_sick'), 'illness_healing');
    expect(sectionFor('visiting_sick_seven_times'), 'illness_healing');
    expect(sectionFor('visiting_sick_encouragement'), 'illness_healing');
    expect(sectionFor('ruqyah_for_illness'), 'illness_healing');
    expect(sectionFor('sneezing_etiquette'), 'daily_etiquette');
    expect(sectionFor('anger_refuge'), 'daily_etiquette');
    expect(sectionsFor('anger_refuge'), ['daily_etiquette']);
    expect(sectionFor('calamity_dua'), 'illness_healing');
    expect(sectionsFor('calamity_dua'), containsAll(['illness_healing', 'trials']));
    expect(sectionFor('condolence_words'), 'trials');
    expect(sectionFor('general_world_hereafter_good'), 'morning_evening');

    final allIds = <String>[];
    for (final section in catalog.sections) {
      if (section.isFavorites) continue;
      allIds.addAll(section.items.map((e) => e.id));
    }
    for (final id in pack006Ids) {
      if (id == 'calamity_dua') {
        expect(allIds.where((x) => x == id).length, 2);
        continue;
      }
      expect(allIds.where((x) => x == id).length, 1);
    }
  });

  test('pack005 sample unchanged', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/travel_dua.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.isAvailable, isTrue);
    expect(item.repeat, 1);
  });
}
