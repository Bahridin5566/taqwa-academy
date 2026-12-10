import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pack016Ids = [
    'parents_mercy',
    'parents_and_believers_forgiveness',
    'noah_parents_home_believers',
    'solomon_gratitude_parents',
    'believers_no_rancor',
    'hearts_not_deviate',
    'believers_forgiveness_mercy',
    'steadfastness_and_victory',
    'reconcile_hearts_and_peace',
    'guidance_piety_chastity_contentment',
  ];

  const catalogOrder = pack016Ids;

  const quranExactArabic = {
    'parents_mercy': 'رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا',
    'parents_and_believers_forgiveness':
        'رَبَّنَا اغْفِرْ لِي وَلِوَالِدَيَّ وَلِلْمُؤْمِنِينَ يَوْمَ يَقُومُ الْحِسَابُ',
    'noah_parents_home_believers':
        'رَبِّ اغْفِرْ لِي وَلِوَالِدَيَّ وَلِمَنْ دَخَلَ بَيْتِيَ مُؤْمِنًا وَلِلْمُؤْمِنِينَ وَالْمُؤْمِنَاتِ، وَلَا تَزِدِ الظَّالِمِينَ إِلَّا تَبَارًا',
    'solomon_gratitude_parents':
        'رَبِّ أَوْزِعْنِي أَنْ أَشْكُرَ نِعْمَتَكَ الَّتِي أَنْعَمْتَ عَلَيَّ وَعَلَى وَالِدَيَّ، وَأَنْ أَعْمَلَ صَالِحًا تَرْضَاهُ، وَأَدْخِلْنِي بِرَحْمَتِكَ فِي عِبَادِكَ الصَّالِحِينَ',
    'believers_no_rancor':
        'رَبَّنَا اغْفِرْ لَنَا وَلِإِخْوَانِنَا الَّذِينَ سَبَقُونَا بِالْإِيمَانِ، وَلَا تَجْعَلْ فِي قُلُوبِنَا غِلًّا لِلَّذِينَ آمَنُوا، رَبَّنَا إِنَّكَ رَءُوفٌ رَحِيمٌ',
    'hearts_not_deviate':
        'رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا، وَهَبْ لَنَا مِنْ لَدُنْكَ رَحْمَةً، إِنَّكَ أَنْتَ الْوَهَّابُ',
    'believers_forgiveness_mercy':
        'رَبَّنَا آمَنَّا فَاغْفِرْ لَنَا وَارْحَمْنَا، وَأَنْتَ خَيْرُ الرَّاحِمِينَ',
    'steadfastness_and_victory':
        'رَبَّنَا اغْفِرْ لَنَا ذُنُوبَنَا وَإِسْرَافَنَا فِي أَمْرِنَا، وَثَبِّتْ أَقْدَامَنَا، وَانْصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ',
  };

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack016Ids) {
      test('pack016 loads $id for $locale', () async {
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

  test('pack016 repeat values are 1', () async {
    for (final id in pack016Ids) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      final item = DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      expect(item.repeat, 1, reason: id);
    }
  });

  test('parents_mercy dual mercy preserved', () async {
    final mercyRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/parents_mercy.json',
    );
    final forgivenessRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/parents_and_believers_forgiveness.json',
    );
    final mercy = DuaItemContent.fromJson(
      jsonDecode(mercyRaw) as Map<String, dynamic>,
    );
    final forgiveness = DuaItemContent.fromJson(
      jsonDecode(forgivenessRaw) as Map<String, dynamic>,
    );
    final arabic = mercy.entries.single.arabic;
    expect(arabic.contains('ارْحَمْهُمَا'), isTrue);
    expect(arabic.contains('رَبَّيَانِي صَغِيرًا'), isTrue);
    expect(arabic.contains('اغْفِرْ'), isFalse);
    expect(mercy.id, isNot(forgiveness.id));
  });

  test('parents forgiveness cards remain separate', () async {
    final ibrahimRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/parents_and_believers_forgiveness.json',
    );
    final noahRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/noah_parents_home_believers.json',
    );
    final ibrahim = DuaItemContent.fromJson(
      jsonDecode(ibrahimRaw) as Map<String, dynamic>,
    );
    final noah = DuaItemContent.fromJson(
      jsonDecode(noahRaw) as Map<String, dynamic>,
    );
    final ibrahimArabic = ibrahim.entries.single.arabic;
    final noahArabic = noah.entries.single.arabic;
    expect(ibrahimArabic.contains('وَلِوَالِدَيَّ'), isTrue);
    expect(ibrahimArabic.contains('وَلِلْمُؤْمِنِينَ'), isTrue);
    expect(ibrahimArabic.contains('يَوْمَ يَقُومُ الْحِسَابُ'), isTrue);
    expect(noahArabic.contains('وَلِمَنْ دَخَلَ بَيْتِيَ مُؤْمِنًا'), isTrue);
    expect(noahArabic.contains('وَلِلْمُؤْمِنِينَ وَالْمُؤْمِنَاتِ'), isTrue);
    expect(noahArabic.contains('إِلَّا تَبَارًا'), isTrue);
    expect(ibrahim.id, isNot(noah.id));
  });

  test('solomon_gratitude_parents vs gratitude_and_offspring_righteousness', () async {
    final solomonRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/solomon_gratitude_parents.json',
    );
    final offspringRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/gratitude_and_offspring_righteousness.json',
    );
    final solomon = DuaItemContent.fromJson(
      jsonDecode(solomonRaw) as Map<String, dynamic>,
    );
    final offspring = DuaItemContent.fromJson(
      jsonDecode(offspringRaw) as Map<String, dynamic>,
    );
    final arabic = solomon.entries.single.arabic;
    expect(arabic.contains('وَعَلَى وَالِدَيَّ'), isTrue);
    expect(arabic.contains('وَأَدْخِلْنِي بِرَحْمَتِكَ'), isTrue);
    expect(arabic.contains('ذُرِّيَّتِي'), isFalse);
    expect(solomon.id, isNot(offspring.id));
  });

  test('believers_no_rancor heart purification', () async {
    final rancorRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/believers_no_rancor.json',
    );
    final reconcileRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/reconcile_hearts_and_peace.json',
    );
    final rancor = DuaItemContent.fromJson(
      jsonDecode(rancorRaw) as Map<String, dynamic>,
    );
    final reconcile = DuaItemContent.fromJson(
      jsonDecode(reconcileRaw) as Map<String, dynamic>,
    );
    final arabic = rancor.entries.single.arabic;
    expect(arabic.contains('سَبَقُونَا بِالْإِيمَانِ'), isTrue);
    expect(arabic.contains('غِلًّا لِلَّذِينَ آمَنُوا'), isTrue);
    expect(arabic.contains('رَءُوفٌ رَحِيمٌ'), isTrue);
    expect(rancor.id, isNot(reconcile.id));
  });

  test('hearts_not_deviate plural forms preserved', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/hearts_not_deviate.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('بَعْدَ إِذْ هَدَيْتَنَا'), isTrue);
    expect(arabic.contains('مِنْ لَدُنْكَ رَحْمَةً'), isTrue);
    expect(arabic.contains('الْوَهَّابُ'), isTrue);
  });

  test('believers_forgiveness_mercy faith and mercy', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/believers_forgiveness_mercy.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('رَبَّنَا آمَنَّا'), isTrue);
    expect(arabic.contains('فَاغْفِرْ لَنَا وَارْحَمْنَا'), isTrue);
  });

  test('steadfastness_and_victory vs steadfast cards', () async {
    final victoryRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/steadfastness_and_victory.json',
    );
    final heartRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/steadfast_heart.json',
    );
    final burialRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_burial_steadfastness.json',
    );
    final victory = DuaItemContent.fromJson(
      jsonDecode(victoryRaw) as Map<String, dynamic>,
    );
    final heart = DuaItemContent.fromJson(
      jsonDecode(heartRaw) as Map<String, dynamic>,
    );
    final burial = DuaItemContent.fromJson(
      jsonDecode(burialRaw) as Map<String, dynamic>,
    );
    final arabic = victory.entries.single.arabic;
    expect(arabic.contains('وَإِسْرَافَنَا فِي أَمْرِنَا'), isTrue);
    expect(arabic.contains('وَثَبِّتْ أَقْدَامَنَا'), isTrue);
    expect(victory.id, isNot(heart.id));
    expect(victory.id, isNot(burial.id));
  });

  test('reconcile_hearts_and_peace cautious source and full text', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/reconcile_hearts_and_peace.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('أَلِّفْ بَيْنَ قُلُوبِنَا'), isTrue);
    expect(arabic.contains('أَصْلِحْ ذَاتَ بَيْنِنَا'), isTrue);
    expect(arabic.contains('سُبُلَ السَّلَامِ'), isTrue);
    expect(arabic.contains('مِنَ الظُّلُمَاتِ إِلَى النُّورِ'), isTrue);
    expect(item.source.toLowerCase(), isNot(contains('сахих')));
    expect(item.source.toLowerCase(), isNot(contains('sahih')));
    expect(item.source.contains('различаются'), isTrue);
  });

  test('guidance_piety_chastity_contentment four qualities', () async {
    final contentmentRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/guidance_piety_chastity_contentment.json',
    );
    final chastityRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/guidance_piety_chastity.json',
    );
    final contentment = DuaItemContent.fromJson(
      jsonDecode(contentmentRaw) as Map<String, dynamic>,
    );
    final chastity = DuaItemContent.fromJson(
      jsonDecode(chastityRaw) as Map<String, dynamic>,
    );
    final arabic = contentment.entries.single.arabic;
    expect(arabic.contains('الْهُدَى'), isTrue);
    expect(arabic.contains('التُّقَى'), isTrue);
    expect(arabic.contains('الْعَفَافَ'), isTrue);
    expect(arabic.contains('الْغِنَى'), isTrue);
    expect(contentment.id, isNot(chastity.id));
    expect(contentment.source.contains('Мас‘уда'), isTrue);
  });

  test('pack016 quranic integrity exact arabic', () async {
    for (final entry in quranExactArabic.entries) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/${entry.key}.json',
      );
      final item = DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      expect(item.entries.single.arabic, entry.value, reason: entry.key);
    }
  });

  test('pack016 catalog placement in quranic_duas', () async {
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

    for (final id in pack016Ids) {
      expect(sectionFor(id), 'quranic_duas', reason: id);
    }

    final section = catalog.sections.firstWhere((s) => s.id == 'quranic_duas');
    final ids = section.items.map((e) => e.id).toList();
    for (var i = 0; i < catalogOrder.length; i++) {
      expect(ids.contains(catalogOrder[i]), isTrue, reason: catalogOrder[i]);
      if (i > 0) {
        expect(
          ids.indexOf(catalogOrder[i]),
          greaterThan(ids.indexOf(catalogOrder[i - 1])),
          reason: '${catalogOrder[i - 1]} before ${catalogOrder[i]}',
        );
      }
    }
    expect(catalog.titleFor('parents_mercy'), 'Милость к родителям');
  });

  test('pack015 sample unchanged', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/newlywed_blessing.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(
      item.entries.single.arabic,
      'بَارَكَ اللَّهُ لَكَ، وَبَارَكَ عَلَيْكَ، وَجَمَعَ بَيْنَكُمَا فِي خَيْرٍ',
    );
    expect(item.repeat, 1);
  });
}
