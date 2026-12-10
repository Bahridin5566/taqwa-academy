import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pack009Ids = [
    'fear_of_shirk',
    'evil_character_actions_desires',
    'loss_of_blessings',
    'severe_trials_bad_fate',
    'laziness_old_age_dajjal_grave',
    'four_trials_after_tashahhud',
    'evil_senses_heart_desire',
    'hunger_and_treachery',
    'evil_of_deeds',
    'debt_enemy_rejoicing',
  ];

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack009Ids) {
      test('pack009 loads $id for $locale', () async {
        final raw = await rootBundle.loadString(
          'assets/content/$locale/duas/items/$id.json',
        );
        final item = DuaItemContent.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
        expect(item.id, id);
        expect(item.isAvailable, isTrue);
        expect(item.entries.single.arabic, isNotEmpty);
        expect(item.source, isNotEmpty);
        expect(item.notes, isNotEmpty);
      });
    }
  }

  test('fear_of_shirk both parts preserved', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/fear_of_shirk.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('وَأَنَا أَعْلَمُ'), isTrue);
    expect(arabic.contains('وَأَسْتَغْفِرُكَ لِمَا لَا أَعْلَمُ'), isTrue);
    expect(item.repeat, isNull);
  });

  test('evil_character_actions_desires three elements in order', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/evil_character_actions_desires.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.indexOf('الْأَخْلَاقِ'), lessThan(arabic.indexOf('الْأَعْمَالِ')));
    expect(arabic.indexOf('الْأَعْمَالِ'), lessThan(arabic.indexOf('الْأَهْوَاءِ')));
  });

  test('loss_of_blessings four protections and niqmat', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/loss_of_blessings.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('زَوَالِ نِعْمَتِكَ'), isTrue);
    expect(arabic.contains('تَحَوُّلِ عَافِيَتِكَ'), isTrue);
    expect(arabic.contains('فُجَاءَةِ نِقْمَتِكَ'), isTrue);
    expect(arabic.contains('جَمِيعِ سَخَطِكَ'), isTrue);
    expect(arabic.contains('فُجَاءَةِ نِعْمَتِكَ'), isFalse);
  });

  test('severe_trials_bad_fate distinct from debt_enemy_rejoicing', () async {
    final severeRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/severe_trials_bad_fate.json',
    );
    final debtRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/debt_enemy_rejoicing.json',
    );
    final severe = DuaItemContent.fromJson(
      jsonDecode(severeRaw) as Map<String, dynamic>,
    );
    final debt = DuaItemContent.fromJson(
      jsonDecode(debtRaw) as Map<String, dynamic>,
    );
    expect(severe.entries.single.arabic.contains('جَهْدِ الْبَلَاءِ'), isTrue);
    expect(debt.entries.single.arabic.contains('غَلَبَةِ الدَّيْنِ'), isTrue);
    expect(severe.entries.single.arabic, isNot(debt.entries.single.arabic));
  });

  test('laziness_old_age_dajjal_grave six parts no dajjal word added', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/laziness_old_age_dajjal_grave.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('الْكَسَلِ'), isTrue);
    expect(arabic.contains('الْهَرَمِ'), isTrue);
    expect(arabic.contains('الْجُبْنِ'), isTrue);
    expect(arabic.contains('الْبُخْلِ'), isTrue);
    expect(arabic.contains('فِتْنَةِ الْمَسِيحِ'), isTrue);
    expect(arabic.contains('عَذَابِ الْقَبْرِ'), isTrue);
    expect(arabic.contains('الدَّجَّالِ'), isFalse);
  });

  test('four_trials_after_tashahhud repeat and prayer note', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/four_trials_after_tashahhud.json',
    );
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    expect(decoded['repeat'], 1);
    final item = DuaItemContent.fromJson(decoded);
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('عَذَابِ جَهَنَّمَ'), isTrue);
    expect(arabic.contains('عَذَابِ الْقَبْرِ'), isTrue);
    expect(arabic.contains('فِتْنَةِ الْمَحْيَا وَالْمَمَاتِ'), isTrue);
    expect(arabic.contains('فِتْنَةِ الْمَسِيحِ الدَّجَّالِ'), isTrue);
    expect(item.notes!.contains('перед салямом'), isTrue);
    expect(item.notes!.contains('после завершения намаза'), isFalse);
  });

  test('evil_senses_heart_desire five parts with maniyyi', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/evil_senses_heart_desire.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('شَرِّ سَمْعِي'), isTrue);
    expect(arabic.contains('شَرِّ بَصَرِي'), isTrue);
    expect(arabic.contains('شَرِّ لِسَانِي'), isTrue);
    expect(arabic.contains('شَرِّ قَلْبِي'), isTrue);
    expect(arabic.contains('شَرِّ مَنِيِّي'), isTrue);
  });

  test('hunger_and_treachery both requests preserved', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/hunger_and_treachery.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('بِئْسَ الضَّجِيعُ'), isTrue);
    expect(arabic.contains('بِئْسَتِ الْبِطَانَةُ'), isTrue);
  });

  test('evil_of_deeds past and future without baAAdu', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/evil_of_deeds.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('شَرِّ مَا عَمِلْتُ'), isTrue);
    expect(arabic.contains('شَرِّ مَا لَمْ أَعْمَلْ'), isTrue);
    expect(arabic.contains('بَعْدُ'), isFalse);
  });

  test('debt_enemy_rejoicing distinct from anxiety_and_debt', () async {
    final debtRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/debt_enemy_rejoicing.json',
    );
    final anxietyRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/anxiety_and_debt.json',
    );
    final debt = DuaItemContent.fromJson(
      jsonDecode(debtRaw) as Map<String, dynamic>,
    );
    final anxiety = DuaItemContent.fromJson(
      jsonDecode(anxietyRaw) as Map<String, dynamic>,
    );
    final arabic = debt.entries.single.arabic;
    expect(arabic.contains('غَلَبَةِ الدَّيْنِ'), isTrue);
    expect(arabic.contains('غَلَبَةِ الْعَدُوِّ'), isTrue);
    expect(arabic.contains('شَمَاتَةِ الْأَعْدَاءِ'), isTrue);
    expect(debt.entries.single.arabic, isNot(anxiety.entries.single.arabic));
  });

  test('pack009 catalog placement and dual registration ru', () async {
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

    expect(sectionsFor('fear_of_shirk'), ['faith_steadfastness']);
    expect(sectionsFor('evil_character_actions_desires'), ['character_heart']);
    expect(sectionsFor('evil_senses_heart_desire'), ['character_heart']);
    expect(sectionsFor('hunger_and_treachery'), ['character_heart']);
    expect(sectionsFor('evil_of_deeds'), ['character_heart']);
    expect(sectionsFor('loss_of_blessings'), ['protection']);
    expect(sectionsFor('severe_trials_bad_fate'), ['protection']);
    expect(sectionsFor('laziness_old_age_dajjal_grave'), ['protection']);
    expect(sectionsFor('debt_enemy_rejoicing'), ['protection']);
    expect(
      sectionsFor('four_trials_after_tashahhud'),
      containsAll(['protection', 'prayer_mosque']),
    );

    final jsonIds = <String>[];
    for (final section in catalog.sections) {
      if (section.isFavorites) continue;
      jsonIds.addAll(section.items.map((e) => e.id));
    }
    for (final id in pack009Ids) {
      if (id == 'four_trials_after_tashahhud') {
        expect(jsonIds.where((x) => x == id).length, 2);
      } else {
        expect(jsonIds.where((x) => x == id).length, 1);
      }
    }

    expect(
      catalog.titleFor('fear_of_shirk'),
      'Защита от осознанного и скрытого ширка',
    );
    expect(
      catalog.titleFor('four_trials_after_tashahhud'),
      'Защита от четырёх великих испытаний',
    );
  });

  test('pack008 sample unchanged', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/help_in_worship.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic.contains('وَحُسْنِ عِبَادَتِكَ'), isTrue);
    expect(item.repeat, 1);
  });
}
