import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pack017Ids = [
    'increase_in_knowledge',
    'fajr_beneficial_knowledge_provision_deeds',
    'refuge_from_useless_knowledge_four',
    'accept_our_deeds',
    'musa_ease_and_eloquence',
    'wisdom_and_righteous_company',
    'need_for_allah_goodness',
    'lawful_sufficiency_and_grace',
    'truthful_entrance_and_exit',
    'make_difficulty_easy',
  ];

  const workStudyOrder = [
    'increase_in_knowledge',
    'fajr_beneficial_knowledge_provision_deeds',
    'refuge_from_useless_knowledge_four',
    'wisdom_and_righteous_company',
    'musa_ease_and_eloquence',
    'truthful_entrance_and_exit',
    'make_difficulty_easy',
  ];

  const quranExactArabic = {
    'increase_in_knowledge': 'رَبِّ زِدْنِي عِلْمًا',
    'accept_our_deeds':
        'رَبَّنَا تَقَبَّلْ مِنَّا، إِنَّكَ أَنْتَ السَّمِيعُ الْعَلِيمُ',
    'musa_ease_and_eloquence':
        'رَبِّ اشْرَحْ لِي صَدْرِي، وَيَسِّرْ لِي أَمْرِي، وَاحْلُلْ عُقْدَةً مِنْ لِسَانِي، يَفْقَهُوا قَوْلِي',
    'wisdom_and_righteous_company':
        'رَبِّ هَبْ لِي حُكْمًا، وَأَلْحِقْنِي بِالصَّالِحِينَ',
    'need_for_allah_goodness':
        'رَبِّ إِنِّي لِمَا أَنْزَلْتَ إِلَيَّ مِنْ خَيْرٍ فَقِيرٌ',
    'truthful_entrance_and_exit':
        'رَبِّ أَدْخِلْنِي مُدْخَلَ صِدْقٍ، وَأَخْرِجْنِي مُخْرَجَ صِدْقٍ، وَاجْعَلْ لِي مِنْ لَدُنْكَ سُلْطَانًا نَصِيرًا',
  };

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack017Ids) {
      test('pack017 loads $id for $locale', () async {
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

  test('pack017 repeat values are 1', () async {
    for (final id in pack017Ids) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      final item = DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      expect(item.repeat, 1, reason: id);
    }
  });

  test('increase_in_knowledge exact and distinct from fajr hadith', () async {
    final increaseRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/increase_in_knowledge.json',
    );
    final fajrRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/fajr_beneficial_knowledge_provision_deeds.json',
    );
    final increase = DuaItemContent.fromJson(
      jsonDecode(increaseRaw) as Map<String, dynamic>,
    );
    final fajr = DuaItemContent.fromJson(
      jsonDecode(fajrRaw) as Map<String, dynamic>,
    );
    expect(increase.entries.single.arabic, 'رَبِّ زِدْنِي عِلْمًا');
    expect(increase.entries.single.arabic.contains('نَافِعًا'), isFalse);
    expect(increase.id, isNot(fajr.id));
  });

  test('fajr_beneficial_knowledge_provision_deeds three requests', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/fajr_beneficial_knowledge_provision_deeds.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('عِلْمًا نَافِعًا'), isTrue);
    expect(arabic.contains('رِزْقًا طَيِّبًا'), isTrue);
    expect(arabic.contains('عَمَلًا مُتَقَبَّلًا'), isTrue);
    expect(item.source.contains('925'), isTrue);
    expect(item.source.contains('Умм Салам'), isTrue);
  });

  test('refuge_from_useless_knowledge_four vs refuge_from_useless_knowledge', () async {
    final fourRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/refuge_from_useless_knowledge_four.json',
    );
    final oldRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/refuge_from_useless_knowledge.json',
    );
    final four = DuaItemContent.fromJson(
      jsonDecode(fourRaw) as Map<String, dynamic>,
    );
    final old = DuaItemContent.fromJson(
      jsonDecode(oldRaw) as Map<String, dynamic>,
    );
    final arabic = four.entries.single.arabic;
    expect(arabic.contains('دُعَاءٍ لَا يُسْمَعُ'), isTrue);
    expect(arabic.contains('دَعْوَةٍ'), isFalse);
    expect(four.id, isNot(old.id));
  });

  test('accept_our_deeds vs submission_and_righteous_descendants', () async {
    final acceptRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/accept_our_deeds.json',
    );
    final submissionRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/submission_and_righteous_descendants.json',
    );
    final accept = DuaItemContent.fromJson(
      jsonDecode(acceptRaw) as Map<String, dynamic>,
    );
    final submission = DuaItemContent.fromJson(
      jsonDecode(submissionRaw) as Map<String, dynamic>,
    );
    final arabic = accept.entries.single.arabic;
    expect(arabic.contains('تَقَبَّلْ مِنَّا'), isTrue);
    expect(arabic.contains('السَّمِيعُ الْعَلِيمُ'), isTrue);
    expect(accept.id, isNot(submission.id));
  });

  test('musa_ease_and_eloquence full block vs make_difficulty_easy', () async {
    final musaRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/musa_ease_and_eloquence.json',
    );
    final easyRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/make_difficulty_easy.json',
    );
    final musa = DuaItemContent.fromJson(
      jsonDecode(musaRaw) as Map<String, dynamic>,
    );
    final easy = DuaItemContent.fromJson(
      jsonDecode(easyRaw) as Map<String, dynamic>,
    );
    final arabic = musa.entries.single.arabic;
    expect(arabic.contains('اشْرَحْ لِي صَدْرِي'), isTrue);
    expect(arabic.contains('وَيَسِّرْ لِي أَمْرِي'), isTrue);
    expect(arabic.contains('وَاحْلُلْ عُقْدَةً مِنْ لِسَانِي'), isTrue);
    expect(arabic.contains('يَفْقَهُوا قَوْلِي'), isTrue);
    expect(musa.id, isNot(easy.id));
    expect(
      easy.entries.single.arabic.contains('الْحَزْنَ إِذَا شِئْتَ سَهْلًا'),
      isTrue,
    );
    expect(easy.entries.single.arabic.contains('يَسِّرْ وَلَا تُعَسِّرْ'), isFalse);
    expect(easy.source.toLowerCase(), isNot(contains('бухари')));
  });

  test('wisdom_and_righteous_company vs righteous_child_ibrahim', () async {
    final wisdomRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/wisdom_and_righteous_company.json',
    );
    final childRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/righteous_child_ibrahim.json',
    );
    final wisdom = DuaItemContent.fromJson(
      jsonDecode(wisdomRaw) as Map<String, dynamic>,
    );
    final child = DuaItemContent.fromJson(
      jsonDecode(childRaw) as Map<String, dynamic>,
    );
    final arabic = wisdom.entries.single.arabic;
    expect(arabic.contains('هَبْ لِي حُكْمًا'), isTrue);
    expect(arabic.contains('أَلْحِقْنِي بِالصَّالِحِينَ'), isTrue);
    expect(arabic.contains('لِسَانَ صِدْقٍ'), isFalse);
    expect(wisdom.id, isNot(child.id));
  });

  test('need_for_allah_goodness vs lawful_sufficiency_and_grace', () async {
    final needRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/need_for_allah_goodness.json',
    );
    final lawfulRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/lawful_sufficiency_and_grace.json',
    );
    final need = DuaItemContent.fromJson(
      jsonDecode(needRaw) as Map<String, dynamic>,
    );
    final lawful = DuaItemContent.fromJson(
      jsonDecode(lawfulRaw) as Map<String, dynamic>,
    );
    final needArabic = need.entries.single.arabic;
    final lawfulArabic = lawful.entries.single.arabic;
    expect(needArabic.contains('لِمَا أَنْزَلْتَ إِلَيَّ'), isTrue);
    expect(needArabic.contains('مِنْ خَيْرٍ فَقِيرٌ'), isTrue);
    expect(lawfulArabic.contains('بِحَلَالِكَ عَنْ حَرَامِكَ'), isTrue);
    expect(lawfulArabic.contains('بِفَضْلِكَ عَمَّنْ سِوَاكَ'), isTrue);
    expect(need.id, isNot(lawful.id));
  });

  test('truthful_entrance_and_exit vs home entry cards', () async {
    final truthfulRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/truthful_entrance_and_exit.json',
    );
    final enteringRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/entering_home.json',
    );
    final leavingRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/leaving_home.json',
    );
    final truthful = DuaItemContent.fromJson(
      jsonDecode(truthfulRaw) as Map<String, dynamic>,
    );
    final entering = DuaItemContent.fromJson(
      jsonDecode(enteringRaw) as Map<String, dynamic>,
    );
    final leaving = DuaItemContent.fromJson(
      jsonDecode(leavingRaw) as Map<String, dynamic>,
    );
    final arabic = truthful.entries.single.arabic;
    expect(arabic.contains('مُدْخَلَ صِدْقٍ'), isTrue);
    expect(arabic.contains('مُخْرَجَ صِدْقٍ'), isTrue);
    expect(arabic.contains('سُلْطَانًا نَصِيرًا'), isTrue);
    expect(truthful.id, isNot(entering.id));
    expect(truthful.id, isNot(leaving.id));
  });

  test('pack017 quranic integrity exact arabic', () async {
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

  test('pack017 catalog placement and fajr reference link', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/catalog.json',
    );
    final catalog = DuasCatalog.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );

    List<String> sectionsFor(String itemId) {
      return catalog.sections
          .where((section) => section.items.any((item) => item.id == itemId))
          .map((section) => section.id)
          .toList();
    }

    final workStudy = catalog.sections.firstWhere((s) => s.id == 'work_study');
    final workIds = workStudy.items.map((e) => e.id).toList();
    for (var i = 0; i < workStudyOrder.length; i++) {
      expect(workIds[i], workStudyOrder[i]);
    }

    final rizq = catalog.sections.firstWhere((s) => s.id == 'rizq');
    expect(rizq.items[0].id, 'need_for_allah_goodness');
    expect(rizq.items[1].id, 'lawful_sufficiency_and_grace');

    final fajrSections = sectionsFor('fajr_beneficial_knowledge_provision_deeds');
    expect(fajrSections, contains('work_study'));
    expect(fajrSections, contains('after_prayer'));
    expect(fajrSections.length, 2);

    expect(sectionsFor('accept_our_deeds'), contains('after_prayer'));
    expect(
      catalog.titleFor('increase_in_knowledge'),
      'Просьба об увеличении знания',
    );
  });

  test('morning_beneficial_knowledge and refuge_from_useless_knowledge unchanged', () async {
    final morningRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/morning_beneficial_knowledge.json',
    );
    final refugeRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/refuge_from_useless_knowledge.json',
    );
    final morning = DuaItemContent.fromJson(
      jsonDecode(morningRaw) as Map<String, dynamic>,
    );
    final refuge = DuaItemContent.fromJson(
      jsonDecode(refugeRaw) as Map<String, dynamic>,
    );
    expect(morning.id, 'morning_beneficial_knowledge');
    expect(refuge.entries.single.arabic.contains('دَعْوَةٍ لَا يُسْتَجَابُ'), isTrue);
  });

  test('pack016 sample unchanged', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/parents_mercy.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(
      item.entries.single.arabic,
      'رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا',
    );
    expect(item.repeat, 1);
  });
}
