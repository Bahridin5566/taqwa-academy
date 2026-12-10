import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const packCounts = {
    '019': 10,
    '020': 10,
    '021': 10,
    '022': 10,
    '023': 10,
    '024': 10,
    '025': 10,
    '026': 4,
  };

  const pack019Ids = [
    'morning_adhkar',
    'evening_adhkar',
    'ayat_al_kursi',
    'three_quls',
    'last_two_ayahs_baqarah',
    'daily_essential_duas',
    'other_after_prayer_adhkar',
    'sleep_ayat_al_kursi',
    'sleep_three_quls',
    'sleep_last_ayahs_baqarah',
  ];

  const pack020Ids = [
    'waking_at_night_dua',
    'after_sleep_dua',
    'gratitude_new_life',
    'after_waking_adhkar',
    'before_wudu',
    'going_to_prayer',
    'before_travel',
    'traveler_dua',
    'returning_home',
    'new_home',
  ];

  const pack021Ids = [
    'for_parents',
    'for_children',
    'for_spouse',
    'newborn',
    'for_family',
    'for_relatives',
    'before_work',
    'before_exam',
    'useful_knowledge',
    'halal_rizq_work',
  ];

  const pack022Ids = [
    'ease_in_affairs',
    'anxiety',
    'grief',
    'fear',
    'illness',
    'distress',
    'poverty',
    'debts',
    'misfortune',
    'during_rain',
  ];

  const pack023Ids = [
    'thunder_lightning',
    'new_moon',
    'from_shaytan',
    'from_evil_eye',
    'from_sorcery',
    'from_harm',
    'protect_children',
    'protect_property',
    'istighfar',
    'forgiveness_sins',
  ];

  const pack024Ids = [
    'repentance_after_mistake',
    'halal_rizq',
    'barakah',
    'ease_debts',
    'success_trade',
    'blessing_work',
    'rabbana_atina',
    'rabbana_ghfir_lana',
    'rabbi_zidni_ilma_quran',
    'rabbighfir_li',
  ];

  const pack025Ids = [
    'rabbishrahli_sadri',
    'rabbi_inni_lima_anzalta',
    'rabbana_la_tuzigh',
    'rabbana_hablana',
    'other_quranic_duas',
    'dua_adam',
    'dua_nuh',
    'dua_ibrahim',
    'dua_musa',
    'dua_yunus',
  ];

  const pack026Ids = [
    'dua_ayyub',
    'dua_zakariya',
    'dua_isa',
    'dua_muhammad',
  ];

  const blockedIds = <String>{};

  const all74Ids = [
    ...pack019Ids,
    ...pack020Ids,
    ...pack021Ids,
    ...pack022Ids,
    ...pack023Ids,
    ...pack024Ids,
    ...pack025Ids,
    ...pack026Ids,
  ];

  test('pack counts sum to 74 editorial ids', () {
    expect(packCounts.values.reduce((a, b) => a + b), 74);
    expect(all74Ids.length, 74);
    expect(all74Ids.toSet().length, 74);
  });

  test('catalog ru contains all 74 ids', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/catalog.json',
    );
    final catalog = DuasCatalog.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final catalogIds = {
      for (final section in catalog.sections)
        for (final item in section.items) item.id,
    };

    for (final id in all74Ids) {
      expect(catalogIds.contains(id), isTrue, reason: id);
    }
  });

  test('integrated ids have item json except editorially blocked', () {
    for (final id in all74Ids) {
      if (blockedIds.contains(id)) {
        expect(
          File('assets/content/ru/duas/items/$id.json').existsSync(),
          isFalse,
          reason: '$id should remain blocked',
        );
        continue;
      }
      expect(
        File('assets/content/ru/duas/items/$id.json').existsSync(),
        isTrue,
        reason: id,
      );
    }
  });

  test('blocked ids remain only catalog placeholders', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/catalog.json',
    );
    final catalog = DuasCatalog.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );

    for (final id in blockedIds) {
      expect(catalog.titleFor(id), isNotEmpty);
      expect(
        File('assets/content/ru/duas/items/$id.json').existsSync(),
        isFalse,
      );
    }
  });

  test('pack026 integrated subset is reference plus collections only', () async {
    final integrated = {'dua_ayyub', 'dua_zakariya', 'dua_muhammad'};
    for (final id in integrated) {
      final raw = File('assets/content/ru/duas/items/$id.json')
          .readAsStringSync();
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final type = decoded['type'];
      expect(type == 'reference' || type == 'collection', isTrue, reason: id);
    }
  });
}
