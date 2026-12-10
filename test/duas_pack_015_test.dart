import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pack015Ids = [
    'newlywed_blessing',
    'spouse_goodness_and_protection',
    'family_comfort_and_leadership',
    'righteous_offspring_zakariyya',
    'not_left_childless',
    'righteous_child_ibrahim',
    'prayer_for_self_and_offspring',
    'gratitude_and_offspring_righteousness',
    'submission_and_righteous_descendants',
    'children_protection_ibrahim',
  ];

  const catalogOrder = [
    'newlywed_blessing',
    'spouse_goodness_and_protection',
    'before_intimacy',
    'family_comfort_and_leadership',
    'prayer_for_self_and_offspring',
    'gratitude_and_offspring_righteousness',
    'submission_and_righteous_descendants',
    'righteous_offspring_zakariyya',
    'not_left_childless',
    'righteous_child_ibrahim',
    'children_protection_ibrahim',
  ];

  const quranExactArabic = {
    'family_comfort_and_leadership':
        'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ، وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا',
    'righteous_offspring_zakariyya':
        'رَبِّ هَبْ لِي مِنْ لَدُنْكَ ذُرِّيَّةً طَيِّبَةً، إِنَّكَ سَمِيعُ الدُّعَاءِ',
    'not_left_childless':
        'رَبِّ لَا تَذَرْنِي فَرْدًا، وَأَنْتَ خَيْرُ الْوَارِثِينَ',
    'righteous_child_ibrahim': 'رَبِّ هَبْ لِي مِنَ الصَّالِحِينَ',
    'prayer_for_self_and_offspring':
        'رَبِّ اجْعَلْنِي مُقِيمَ الصَّلَاةِ وَمِنْ ذُرِّيَّتِي، رَبَّنَا وَتَقَبَّلْ دُعَاءِ',
    'gratitude_and_offspring_righteousness':
        'رَبِّ أَوْزِعْنِي أَنْ أَشْكُرَ نِعْمَتَكَ الَّتِي أَنْعَمْتَ عَلَيَّ وَعَلَى وَالِدَيَّ، وَأَنْ أَعْمَلَ صَالِحًا تَرْضَاهُ، وَأَصْلِحْ لِي فِي ذُرِّيَّتِي، إِنِّي تُبْتُ إِلَيْكَ وَإِنِّي مِنَ الْمُسْلِمِينَ',
    'submission_and_righteous_descendants':
        'رَبَّنَا وَاجْعَلْنَا مُسْلِمَيْنِ لَكَ، وَمِنْ ذُرِّيَّتِنَا أُمَّةً مُسْلِمَةً لَكَ، وَأَرِنَا مَنَاسِكَنَا وَتُبْ عَلَيْنَا، إِنَّكَ أَنْتَ التَّوَّابُ الرَّحِيمُ',
  };

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack015Ids) {
      test('pack015 loads $id for $locale', () async {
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

  test('pack015 repeat values are 1', () async {
    for (final id in pack015Ids) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      final item = DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      expect(item.repeat, 1, reason: id);
    }
  });

  test('newlywed_blessing three parts and fi khayr', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/newlywed_blessing.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('بَارَكَ اللَّهُ لَكَ'), isTrue);
    expect(arabic.contains('وَبَارَكَ عَلَيْكَ'), isTrue);
    expect(arabic.contains('وَجَمَعَ بَيْنَكُمَا فِي خَيْرٍ'), isTrue);
    expect(arabic.contains('عَلَى خَيْرٍ'), isFalse);
    expect(item.source.contains('1091'), isTrue);
    expect(item.source.contains('хороший и достоверный'), isTrue);
  });

  test('spouse_goodness_and_protection feminine forms preserved', () async {
    final spouseRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/spouse_goodness_and_protection.json',
    );
    final intimacyRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/before_intimacy.json',
    );
    final spouse = DuaItemContent.fromJson(
      jsonDecode(spouseRaw) as Map<String, dynamic>,
    );
    final intimacy = DuaItemContent.fromJson(
      jsonDecode(intimacyRaw) as Map<String, dynamic>,
    );
    final arabic = spouse.entries.single.arabic;
    expect(arabic.contains('خَيْرَهَا'), isTrue);
    expect(arabic.contains('جَبَلْتَهَا'), isTrue);
    expect(arabic.contains('شَرِّهَا'), isTrue);
    expect(arabic.contains('خَيْرَ مَا جَبَلْتَهَا عَلَيْهِ'), isTrue);
    expect(arabic.contains('وَشَرِّ مَا جَبَلْتَهَا عَلَيْهِ'), isTrue);
    expect(spouse.id, isNot(intimacy.id));
  });

  test('family offspring and protection cards remain separate', () async {
    final zakRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/righteous_offspring_zakariyya.json',
    );
    final childlessRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/not_left_childless.json',
    );
    final ibrahimRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/righteous_child_ibrahim.json',
    );
    final zak = DuaItemContent.fromJson(
      jsonDecode(zakRaw) as Map<String, dynamic>,
    );
    final childless = DuaItemContent.fromJson(
      jsonDecode(childlessRaw) as Map<String, dynamic>,
    );
    final ibrahim = DuaItemContent.fromJson(
      jsonDecode(ibrahimRaw) as Map<String, dynamic>,
    );
    expect(zak.entries.single.arabic.contains('مِنْ لَدُنْكَ ذُرِّيَّةً طَيِّبَةً'), isTrue);
    expect(zak.entries.single.arabic.contains('إِنَّكَ سَمِيعُ الدُّعَاءِ'), isTrue);
    expect(childless.entries.single.arabic.contains('وَأَنْتَ خَيْرُ الْوَارِثِينَ'), isTrue);
    expect(ibrahim.entries.single.arabic, 'رَبِّ هَبْ لِي مِنَ الصَّالِحِينَ');
    expect(zak.id, isNot(childless.id));
    expect(zak.id, isNot(ibrahim.id));
    expect(childless.id, isNot(ibrahim.id));
  });

  test('prayer_for_self_and_offspring vs help_in_worship', () async {
    final prayerRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/prayer_for_self_and_offspring.json',
    );
    final helpRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/help_in_worship.json',
    );
    final prayer = DuaItemContent.fromJson(
      jsonDecode(prayerRaw) as Map<String, dynamic>,
    );
    final help = DuaItemContent.fromJson(
      jsonDecode(helpRaw) as Map<String, dynamic>,
    );
    final arabic = prayer.entries.single.arabic;
    expect(arabic.contains('وَمِنْ ذُرِّيَّتِي'), isTrue);
    expect(arabic.contains('وَتَقَبَّلْ دُعَاءِ'), isTrue);
    expect(arabic.contains('دُعَائِي'), isFalse);
    expect(prayer.id, isNot(help.id));
  });

  test('gratitude_and_offspring_righteousness full verse', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/gratitude_and_offspring_righteousness.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('وَعَلَى وَالِدَيَّ'), isTrue);
    expect(arabic.contains('وَأَصْلِحْ لِي فِي ذُرِّيَّتِي'), isTrue);
    expect(arabic.contains('إِنِّي تُبْتُ إِلَيْكَ'), isTrue);
  });

  test('submission_and_righteous_descendants dual form preserved', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/submission_and_righteous_descendants.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('مُسْلِمَيْنِ لَكَ'), isTrue);
    expect(arabic.contains('أُمَّةً مُسْلِمَةً لَكَ'), isTrue);
    expect(arabic.contains('وَأَرِنَا مَنَاسِكَنَا'), isTrue);
  });

  test('children_protection_ibrahim dual protection formula', () async {
    final childRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/children_protection_ibrahim.json',
    );
    final eveningRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/evening_creation_protection.json',
    );
    final stoppingRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/stopping_place.json',
    );
    final child = DuaItemContent.fromJson(
      jsonDecode(childRaw) as Map<String, dynamic>,
    );
    final evening = DuaItemContent.fromJson(
      jsonDecode(eveningRaw) as Map<String, dynamic>,
    );
    final stopping = DuaItemContent.fromJson(
      jsonDecode(stoppingRaw) as Map<String, dynamic>,
    );
    final arabic = child.entries.single.arabic;
    expect(arabic.contains('أُعِيذُكُمَا'), isTrue);
    expect(arabic.contains('بِكَلِمَاتِ اللَّهِ التَّامَّةِ'), isTrue);
    expect(arabic.contains('مِنْ كُلِّ شَيْطَانٍ وَهَامَّةٍ'), isTrue);
    expect(arabic.contains('وَمِنْ كُلِّ عَيْنٍ لَامَّةٍ'), isTrue);
    expect(arabic.contains('التَّامَّاتِ'), isFalse);
    expect(child.id, isNot(evening.id));
    expect(child.id, isNot(stopping.id));
  });

  test('pack015 quranic integrity exact arabic', () async {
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

  test('before_intimacy unchanged and not duplicated', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/before_intimacy.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.id, 'before_intimacy');
    expect(
      item.entries.single.arabic,
      'بِسْمِ اللَّهِ، اللَّهُمَّ جَنِّبْنَا الشَّيْطَانَ، وَجَنِّبِ الشَّيْطَانَ مَا رَزَقْتَنَا',
    );
    expect(item.source, 'Хадис, аль-Бухари, № 6388');
    expect(item.repeat, isNull);
  });

  test('pack015 catalog placement in family section', () async {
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

    for (final id in pack015Ids) {
      expect(sectionFor(id), 'family', reason: id);
    }
    expect(sectionFor('before_intimacy'), 'family');

    final family = catalog.sections.firstWhere((s) => s.id == 'family');
    final ids = family.items.map((e) => e.id).toList();
    for (var i = 0; i < catalogOrder.length; i++) {
      expect(ids[i], catalogOrder[i]);
    }
    expect(
      catalog.titleFor('newlywed_blessing'),
      'Поздравление молодожёнов',
    );
    expect(
      ids.where((id) => id == 'before_intimacy').length,
      1,
    );
  });

  test('pack014 sample unchanged', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/dying_person_shahada.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic, 'لَا إِلَهَ إِلَّا اللَّهُ');
    expect(item.repeat, isNull);
  });
}
