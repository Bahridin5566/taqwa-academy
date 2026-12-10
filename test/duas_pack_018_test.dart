import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const physicalIds = [
    'ayyub_affliction_mercy',
    'healing_lord_of_mankind',
    'body_pain_three_and_seven',
    'visit_sick_healing_seven',
    'visit_sick_no_harm_purification',
    'ruqyah_in_name_of_allah',
    'healing_with_soil_and_saliva',
    'refuge_from_severe_diseases',
    'fever_cooling_supplication',
  ];

  const catalogOrder = [
    'ayyub_affliction_mercy',
    'calamity_dua',
    'healing_lord_of_mankind',
    'ruqyah_in_name_of_allah',
    'body_pain_three_and_seven',
    'visit_sick_healing_seven',
    'visit_sick_no_harm_purification',
    'healing_with_soil_and_saliva',
    'refuge_from_severe_diseases',
    'fever_cooling_supplication',
    'pain_in_body',
    'healing_sick',
    'visiting_sick_seven_times',
    'visiting_sick_encouragement',
    'ruqyah_for_illness',
  ];

  const medicalDisclaimerRu =
      'Дуа и дозволенная рукъя являются формами поклонения и обращения к Аллаху. '
      'Они не заменяют медицинское обследование, не отменяют назначенное лечение '
      'и не являются основанием откладывать срочную помощь.';

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in physicalIds) {
      test('pack018 loads $id for $locale', () async {
        final raw = await rootBundle.loadString(
          'assets/content/$locale/duas/items/$id.json',
        );
        final item = DuaItemContent.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
        expect(item.id, id);
        expect(item.isAvailable, isTrue);
        if (id == 'body_pain_three_and_seven') {
          expect(item.entries.length, 2);
          expect(item.source, isEmpty);
        } else {
          expect(item.entries.single.arabic, isNotEmpty);
          expect(item.source, isNotEmpty);
          expect(item.notes, isNotEmpty);
        }
      });
    }
  }

  test('pack018 repeat values', () async {
    final repeatOne = [
      'ayyub_affliction_mercy',
      'healing_lord_of_mankind',
      'visit_sick_no_harm_purification',
      'ruqyah_in_name_of_allah',
      'healing_with_soil_and_saliva',
      'refuge_from_severe_diseases',
      'fever_cooling_supplication',
    ];
    for (final id in repeatOne) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      final item = DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      expect(item.repeat, 1, reason: id);
    }

    final sevenRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/visit_sick_healing_seven.json',
    );
    final seven = DuaItemContent.fromJson(
      jsonDecode(sevenRaw) as Map<String, dynamic>,
    );
    expect(seven.repeat, 7);
  });

  test('body_pain_three_and_seven entries and repeats', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/body_pain_three_and_seven.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.length, 2);
    expect(item.entries[0].repeat, 3);
    expect(item.entries[1].repeat, 7);
    expect(item.entries[0].arabic, 'بِسْمِ اللَّهِ');
    expect(item.entries[1].arabic.contains('بِعِزَّةِ اللَّهِ وَقُدْرَتِهِ'), isTrue);
    expect(
      item.entries[1].arabic.contains('مِنْ شَرِّ مَا أَجِدُ وَأُحَاذِرُ'),
      isTrue,
    );
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    expect(decoded.containsKey('repeat'), isFalse);
  });

  test('pack018 key arabic fragments ru', () async {
    Future<String> ar(String id) async {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      final item = DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      if (id == 'body_pain_three_and_seven') {
        return item.entries.map((e) => e.arabic).join(' ');
      }
      return item.entries.single.arabic;
    }

    final ayyub = await ar('ayyub_affliction_mercy');
    expect(ayyub.contains('مَسَّنِيَ الضُّرُّ'), isTrue);
    expect(ayyub.contains('أَرْحَمُ الرَّاحِمِينَ'), isTrue);
    expect(ayyub.contains('رَبِّ'), isFalse);

    final healing = await ar('healing_lord_of_mankind');
    expect(healing.contains('أَذْهِبِ الْبَأْسَ'), isTrue);
    expect(healing.contains('أَنْتَ الشَّافِي'), isTrue);
    expect(healing.contains('لَا شِفَاءَ إِلَّا شِفَاؤُكَ'), isTrue);
    expect(healing.contains('لَا يُغَادِرُ سَقَمًا'), isTrue);

    final visit = await ar('visit_sick_healing_seven');
    expect(visit.contains('اللَّهَ الْعَظِيمَ'), isTrue);
    expect(visit.contains('رَبَّ الْعَرْشِ الْعَظِيمِ'), isTrue);
    expect(visit.contains('أَنْ يَشْفِيَكَ'), isTrue);

    final comfort = await ar('visit_sick_no_harm_purification');
    expect(comfort.contains('طَهُورٌ إِنْ شَاءَ اللَّهُ'), isTrue);

    final ruqyah = await ar('ruqyah_in_name_of_allah');
    expect(ruqyah.contains('مِنْ كُلِّ شَيْءٍ يُؤْذِيكَ'), isTrue);
    expect(ruqyah.contains('أَوْ عَيْنِ حَاسِدٍ'), isTrue);
    expect(ruqyah.contains('اللَّهُ يَشْفِيكَ'), isTrue);
    expect('بِسْمِ اللَّهِ أَرْقِيكَ'.allMatches(ruqyah).length, 2);

    final soil = await ar('healing_with_soil_and_saliva');
    expect(soil.contains('تُرْبَةُ أَرْضِنَا'), isTrue);
    expect(soil.contains('بِرِيقَةِ بَعْضِنَا'), isTrue);
    expect(soil.contains('بِإِذْنِ رَبِّنَا'), isTrue);

    final refuge = await ar('refuge_from_severe_diseases');
    expect(refuge.contains('الْبَرَصِ'), isTrue);
    expect(refuge.contains('الْجُنُونِ'), isTrue);
    expect(refuge.contains('الْجُذَامِ'), isTrue);
    expect(refuge.contains('سَيِّئِ الْأَسْقَامِ'), isTrue);

    final fever = await ar('fever_cooling_supplication');
    expect(fever.contains('أَذْهِبِ الْبَأْسَ'), isTrue);
    expect(fever.contains('أَنْتَ الشَّافِي'), isTrue);
    expect(fever.contains('لَا شِفَاءَ إِلَّا شِفَاؤُكَ'), isFalse);
  });

  test('illness_reward links to calamity_dua without duplicate file', () async {
    var exists = false;
    try {
      await rootBundle.loadString(
        'assets/content/ru/duas/items/illness_reward_and_replacement.json',
      );
      exists = true;
    } catch (_) {}

    expect(exists, isFalse);

    final calamityRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/calamity_dua.json',
    );
    final calamity = DuaItemContent.fromJson(
      jsonDecode(calamityRaw) as Map<String, dynamic>,
    );
    final arabic = calamity.entries.single.arabic;
    expect(arabic.contains('إِنَّا لِلَّهِ وَإِنَّا إِلَيْهِ رَاجِعُونَ'), isTrue);
    expect(arabic.contains('أْجُرْنِي فِي مُصِيبَتِي'), isTrue);
    expect(arabic.contains('وَأَخْلِفْ لِي خَيْرًا مِنْهَا'), isTrue);
  });

  test('fever card is short form distinct from healing_lord_of_mankind', () async {
    final feverRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/fever_cooling_supplication.json',
    );
    final healingRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/healing_lord_of_mankind.json',
    );
    final fever = DuaItemContent.fromJson(
      jsonDecode(feverRaw) as Map<String, dynamic>,
    );
    final healing = DuaItemContent.fromJson(
      jsonDecode(healingRaw) as Map<String, dynamic>,
    );
    expect(fever.entries.single.arabic, isNot(healing.entries.single.arabic));
    expect(fever.id, isNot(healing.id));
  });

  test('pack018 catalog placement illness_healing ru', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/catalog.json',
    );
    final catalog = DuasCatalog.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );

    DuaCatalogSection? illness;
    for (final section in catalog.sections) {
      if (section.id == 'illness_healing') {
        illness = section;
        break;
      }
    }
    expect(illness, isNotNull);
    expect(
      illness!.items.map((e) => e.id).toList(),
      catalogOrder,
    );
    expect(illness.disclaimer, medicalDisclaimerRu);
    expect(
      catalog.titleFor('calamity_dua', sectionId: 'illness_healing'),
      'При бедствии или утрате',
    );
    expect(
      catalog.titleFor('calamity_dua', sectionId: 'trials'),
      'Награда при испытании и лучшее возмещение',
    );

    List<String> sectionsFor(String itemId) {
      return catalog.sections
          .where((s) => s.items.any((item) => item.id == itemId))
          .map((s) => s.id)
          .toList();
    }

    expect(sectionsFor('calamity_dua'), containsAll(['trials', 'illness_healing']));
    expect(sectionsFor('calamity_dua').length, 2);
  });

  test('medical disclaimer in all locales', () async {
    for (final locale in ['ru', 'en', 'tg', 'uz']) {
      final raw = await rootBundle.loadString(
        'assets/content/$locale/duas/catalog.json',
      );
      final catalog = DuasCatalog.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      final illness = catalog.sections.firstWhere(
        (s) => s.id == 'illness_healing',
      );
      expect(illness.disclaimer, isNotNull);
      expect(illness.disclaimer!.isNotEmpty, isTrue);
    }
  });

  test('pack018 ids distinct from related cards', () async {
    expect('ayyub_affliction_mercy', isNot('healing_lord_of_mankind'));
    expect('healing_lord_of_mankind', isNot('visit_sick_healing_seven'));
    expect('body_pain_three_and_seven', isNot('ruqyah_in_name_of_allah'));
    expect('visit_sick_healing_seven', isNot('visit_sick_no_harm_purification'));
    expect('healing_with_soil_and_saliva', isNot('healing_lord_of_mankind'));

    final catalogRaw = await rootBundle.loadString(
      'assets/content/ru/duas/catalog.json',
    );
    final catalog = DuasCatalog.fromJson(
      jsonDecode(catalogRaw) as Map<String, dynamic>,
    );
    final allIds = <String>[];
    for (final section in catalog.sections) {
      if (section.isFavorites) continue;
      allIds.addAll(section.items.map((e) => e.id));
    }
    for (final id in physicalIds) {
      expect(allIds.where((x) => x == id).length, 1, reason: id);
    }
  });

  test('healing_with_soil_and_saliva sanitary warning in notes', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/healing_with_soil_and_saliva.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.notes!.contains('инфекц'), isTrue);
    expect(item.notes!.contains('открытых ран'), isTrue);
  });

  test('pack006 sample cards unchanged', () async {
    final painRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/pain_in_body.json',
    );
    final calamityRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/calamity_dua.json',
    );
    final pain = DuaItemContent.fromJson(
      jsonDecode(painRaw) as Map<String, dynamic>,
    );
    final calamity = DuaItemContent.fromJson(
      jsonDecode(calamityRaw) as Map<String, dynamic>,
    );
    expect(pain.entries[1].arabic.contains('أَعُوذُ بِاللَّهِ'), isTrue);
    expect(calamity.source, 'Хадис, Муслим, № 918');
  });
}
