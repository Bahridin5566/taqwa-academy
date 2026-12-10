import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pack014Ids = [
    'dying_person_shahada',
    'funeral_living_and_dead',
    'funeral_deceased_full',
    'funeral_deceased_protection',
    'funeral_child_supplication',
    'placing_deceased_in_grave',
    'after_burial_steadfastness',
    'visiting_graves',
    'prophetic_condolence',
    'general_condolence_prayer',
  ];

  const repeatOneIds = [
    'funeral_living_and_dead',
    'funeral_deceased_full',
    'funeral_deceased_protection',
    'funeral_child_supplication',
    'placing_deceased_in_grave',
    'visiting_graves',
    'prophetic_condolence',
    'general_condolence_prayer',
  ];

  const repeatNullIds = [
    'dying_person_shahada',
    'after_burial_steadfastness',
  ];

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack014Ids) {
      test('pack014 loads $id for $locale', () async {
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

  test('pack014 repeat values', () async {
    for (final id in repeatOneIds) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      final item = DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      expect(item.repeat, 1, reason: id);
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

  test('dying_person_shahada exact text and distinct from tahlil', () async {
    final shahadaRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/dying_person_shahada.json',
    );
    final tahlilRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/la_ilaha_illallah_wahdahu.json',
    );
    final shahada = DuaItemContent.fromJson(
      jsonDecode(shahadaRaw) as Map<String, dynamic>,
    );
    final tahlil = DuaItemContent.fromJson(
      jsonDecode(tahlilRaw) as Map<String, dynamic>,
    );
    expect(shahada.entries.single.arabic, 'لَا إِلَهَ إِلَّا اللَّهُ');
    expect(shahada.repeat, isNull);
    expect(shahada.id, isNot(tahlil.id));
  });

  test('funeral_living_and_dead four pairs preserved', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/funeral_living_and_dead.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('وَصَغِيرِنَا وَكَبِيرِنَا'), isTrue);
    expect(arabic.contains('وَذَكَرِنَا وَأُنْثَانَا'), isTrue);
    expect(arabic.contains('فَأَحْيِهِ عَلَى الْإِسْلَامِ'), isTrue);
    expect(arabic.contains('فَتَوَفَّهُ عَلَى الْإِيمَانِ'), isTrue);
    expect(arabic.contains('وَلَا تُضِلَّنَا بَعْدَهُ'), isTrue);
  });

  test('funeral_deceased_full complete masculine text', () async {
    final fullRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/funeral_deceased_full.json',
    );
    final livingRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/funeral_living_and_dead.json',
    );
    final purificationRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/prayer_opening_purification.json',
    );
    final full = DuaItemContent.fromJson(
      jsonDecode(fullRaw) as Map<String, dynamic>,
    );
    final living = DuaItemContent.fromJson(
      jsonDecode(livingRaw) as Map<String, dynamic>,
    );
    final purification = DuaItemContent.fromJson(
      jsonDecode(purificationRaw) as Map<String, dynamic>,
    );
    final arabic = full.entries.single.arabic;
    expect(arabic.contains('وَعَافِهِ وَاعْفُ عَنْهُ'), isTrue);
    expect(arabic.contains('وَأَكْرِمْ نُزُلَهُ'), isTrue);
    expect(arabic.contains('بِالْمَاءِ وَالثَّلْجِ وَالْبَرَدِ'), isTrue);
    expect(arabic.contains('وَأَدْخِلْهُ الْجَنَّةَ'), isTrue);
    expect(arabic.contains('لَهُ'), isTrue);
    expect(full.id, isNot(living.id));
    expect(full.id, isNot(purification.id));
  });

  test('funeral_deceased_protection placeholder preserved', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/funeral_deceased_protection.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('فُلَانَ بْنَ فُلَانٍ'), isTrue);
    expect(arabic.contains('فِي ذِمَّتِكَ وَحَبْلِ جِوَارِكَ'), isTrue);
    expect(arabic.contains('فِتْنَةَ الْقَبْرِ'), isTrue);
  });

  test('funeral_child_supplication cautious source', () async {
    final childRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/funeral_child_supplication.json',
    );
    final fullRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/funeral_deceased_full.json',
    );
    final child = DuaItemContent.fromJson(
      jsonDecode(childRaw) as Map<String, dynamic>,
    );
    final full = DuaItemContent.fromJson(
      jsonDecode(fullRaw) as Map<String, dynamic>,
    );
    final arabic = child.entries.single.arabic;
    expect(arabic.contains('أَجْرًا وَذُخْرًا'), isTrue);
    expect(arabic.contains('شَافِعًا وَمُشَفَّعًا'), isTrue);
    expect(child.source.contains('сподвижников'), isTrue);
    expect(child.source.toLowerCase().contains('бухари'), isFalse);
    expect(child.id, isNot(full.id));
  });

  test('placing_deceased_in_grave uses sunnah wording', () async {
    final placingRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/placing_deceased_in_grave.json',
    );
    final visitingRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/visiting_graves.json',
    );
    final placing = DuaItemContent.fromJson(
      jsonDecode(placingRaw) as Map<String, dynamic>,
    );
    final visiting = DuaItemContent.fromJson(
      jsonDecode(visitingRaw) as Map<String, dynamic>,
    );
    final arabic = placing.entries.single.arabic;
    expect(arabic.contains('عَلَى سُنَّةِ رَسُولِ اللَّهِ'), isTrue);
    expect(arabic.contains('مِلَّةِ'), isFalse);
    expect(placing.id, isNot(visiting.id));
  });

  test('after_burial_steadfastness vs steadfast_heart', () async {
    final burialRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_burial_steadfastness.json',
    );
    final heartRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/steadfast_heart.json',
    );
    final burial = DuaItemContent.fromJson(
      jsonDecode(burialRaw) as Map<String, dynamic>,
    );
    final heart = DuaItemContent.fromJson(
      jsonDecode(heartRaw) as Map<String, dynamic>,
    );
    expect(burial.entries.single.arabic.contains('اللَّهُمَّ ثَبِّتْهُ'), isTrue);
    expect(burial.repeat, isNull);
    expect(burial.id, isNot(heart.id));
  });

  test('visiting_graves full text', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/visiting_graves.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('نَسْأَلُ اللَّهَ لَنَا وَلَكُمُ الْعَافِيَةَ'), isTrue);
    expect(arabic.contains('مِنَ الْمُؤْمِنِينَ وَالْمُسْلِمِينَ'), isTrue);
  });

  test('condolence cards remain separate', () async {
    final propheticRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/prophetic_condolence.json',
    );
    final generalRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/general_condolence_prayer.json',
    );
    final existingRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/condolence_words.json',
    );
    final calamityRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/calamity_dua.json',
    );
    final prophetic = DuaItemContent.fromJson(
      jsonDecode(propheticRaw) as Map<String, dynamic>,
    );
    final general = DuaItemContent.fromJson(
      jsonDecode(generalRaw) as Map<String, dynamic>,
    );
    final existing = DuaItemContent.fromJson(
      jsonDecode(existingRaw) as Map<String, dynamic>,
    );
    final calamity = DuaItemContent.fromJson(
      jsonDecode(calamityRaw) as Map<String, dynamic>,
    );
    expect(
      prophetic.entries.single.arabic.contains('فَلْتَصْبِرْ وَلْتَحْتَسِبْ'),
      isTrue,
    );
    expect(
      general.entries.single.arabic.contains('أَعْظَمَ اللَّهُ أَجْرَكَ'),
      isTrue,
    );
    expect(general.entries.single.arabic.contains('وَغَفَرَ لِمَيِّتِكَ'), isTrue);
    expect(general.source.contains('ан-Навави'), isTrue);
    expect(prophetic.id, isNot(general.id));
    expect(prophetic.id, isNot(calamity.id));
    expect(
      prophetic.entries.single.arabic,
      existing.entries.single.arabic,
    );
    expect(prophetic.id, isNot(existing.id));
  });

  test('pack014 catalog placement in funeral_janaza', () async {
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

    for (final id in pack014Ids) {
      expect(sectionFor(id), 'funeral_janaza', reason: id);
    }

    final section = catalog.sections.firstWhere((s) => s.id == 'funeral_janaza');
    final ids = section.items.map((e) => e.id).toList();
    expect(ids, pack014Ids);
    expect(
      catalog.titleFor('funeral_deceased_full'),
      'Полная дуа за умершего в джаназа-намазе',
    );
  });

  test('condolence_words unchanged in trials section', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/catalog.json',
    );
    final catalog = DuasCatalog.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final trials = catalog.sections.firstWhere((s) => s.id == 'trials');
    expect(trials.items.any((item) => item.id == 'condolence_words'), isTrue);
  });

  test('pack013 sample unchanged', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_prayer_istighfar.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic, 'أَسْتَغْفِرُ اللَّهَ');
    expect(item.repeat, 3);
  });
}
