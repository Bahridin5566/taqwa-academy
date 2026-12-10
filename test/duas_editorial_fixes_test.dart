import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/data/duas_content_service.dart';
import 'package:taqwa_academy/features/duas/domain/dua_detail_route_args.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const previouslyEmptyIds = [
    'straighten_rows',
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
    'rabbana_ghfir_lana',
    'dua_isa',
  ];

  test('all 13 previously empty IDs now have JSON in all locales', () {
    for (final locale in ['ru', 'en', 'tg', 'uz']) {
      for (final id in previouslyEmptyIds) {
        expect(
          File('assets/content/$locale/duas/items/$id.json').existsSync(),
          isTrue,
          reason: '$locale/$id',
        );
      }
    }
  });

  test('rabbana_ghfir_lana is physical ayah 3:147', () async {
    const arabicStart = 'رَبَّنَا اغْفِرْ لَنَا ذُنُوبَنَا';

    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/rabbana_ghfir_lana.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.kind, DuaItemKind.physical);
    expect(item.source.contains('3:147'), isTrue);
    expect(item.entries.single.arabic.startsWith(arabicStart), isTrue);
  });

  test('opening_takbir is standalone Allahu akbar not travel card', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/opening_takbir.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.kind, DuaItemKind.physical);
    expect(item.entries.single.arabic, 'اللَّهُ أَكْبَرُ');
    expect(item.entries.length, 1);
    expect(item.entries.single.arabic.contains('سُبْحَانَ'), isFalse);
  });

  test(
    'before_wudu is separate physical bismillah not before_eating reference',
    () async {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/before_wudu.json',
      );
      final item = DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      expect(item.kind, DuaItemKind.physical);
      expect(item.relatedDuaId, isNull);
      expect(item.entries.single.arabic, 'بِسْمِ اللَّهِ');
      expect(item.notes!.contains('омовен'), isTrue);
    },
  );

  test('yunus_dua translation has no English fragment', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/yunus_dua.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.translation.contains('among'), isFalse);
    expect(item.entries.single.translation.contains('несправедлив'), isTrue);
    expect(
      item.entries.single.arabic,
      'لَا إِلَهَ إِلَّا أَنْتَ، سُبْحَانَكَ، إِنِّي كُنْتُ مِنَ الظَّالِمِينَ',
    );
  });

  test('rabbi_zidni_ilma is reference to increase_in_knowledge', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/rabbi_zidni_ilma.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.kind, DuaItemKind.reference);
    expect(item.relatedDuaId, 'increase_in_knowledge');
  });

  test('rabbighfir_li uses full ayah 23:118', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/rabbighfir_li.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.source.contains('23:118'), isTrue);
    expect(item.entries.single.arabic.contains('وَارْحَمْ'), isTrue);
    expect(item.entries.single.arabic.contains('لِي'), isFalse);
  });

  test('dua_isa collection has two separate Quranic cards', () async {
    final service = DuasContentService(locale: const Locale('ru'));
    final collection = await service.loadItem('dua_isa');
    expect(collection!.itemIds, [
      'isa_table_spread',
      'isa_servants_forgiveness',
    ]);

    final first = await service.resolveItem('isa_table_spread');
    final second = await service.resolveItem('isa_servants_forgiveness');
    expect(first!.entries.single.arabic.contains('مَائِدَةً'), isTrue);
    expect(second!.entries.single.arabic.contains('عِبَادُكَ'), isTrue);
  });

  test('dua_muhammad has four Quranic items', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/dua_muhammad.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.itemIds, [
      'rabbi_zidni_ilma_quran',
      'truthful_entrance_and_exit',
      'prophet_refuge_from_devils',
      'prophet_judge_with_truth',
    ]);
  });

  test('dua_nuh has three Noah duas', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/dua_nuh.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.itemIds, [
      'noah_parents_home_believers',
      'noah_help_against_denial',
      'noah_blessed_landing',
    ]);
  });

  test('other_quranic_duas includes rabbana_ghfir_lana', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/other_quranic_duas.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.itemIds.contains('rabbana_ghfir_lana'), isTrue);
  });

  test('daily_essential_duas includes before_wudu', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/daily_essential_duas.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.itemIds.contains('before_wudu'), isTrue);
  });

  test('from_shaytan overrides anger_refuge collection title', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/from_shaytan.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.itemTitles['anger_refuge'], 'Защита от шайтана при гневе');
  });

  test('morning and evening by Allah cite their matching wordings', () {
    for (final locale in const ['ru', 'tg', 'uz', 'en']) {
      final morning =
          jsonDecode(
                File(
                  'assets/content/$locale/duas/items/morning_by_allah.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;
      final evening =
          jsonDecode(
                File(
                  'assets/content/$locale/duas/items/evening_by_allah.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;

      expect(morning['source'] as String, contains('5068'), reason: locale);
      expect(evening['source'] as String, contains('3868'), reason: locale);
      expect(
        (morning['entries'] as List<dynamic>).single['arabic'] as String,
        endsWith('وَإِلَيْكَ النُّشُورُ'),
        reason: locale,
      );
      expect(
        (evening['entries'] as List<dynamic>).single['arabic'] as String,
        endsWith('وَإِلَيْكَ الْمَصِيرُ'),
        reason: locale,
      );
    }
  });

  test('raditu billahi three repetitions cite the matching narration', () {
    for (final locale in const ['ru', 'tg', 'uz', 'en']) {
      final item =
          jsonDecode(
                File(
                  'assets/content/$locale/duas/items/raditu_billahi.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;
      expect(item['source'] as String, contains('18967'), reason: locale);
      expect(item['repeat'], 3, reason: locale);
      expect(
        (item['entries'] as List<dynamic>).single['arabic'] as String,
        'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ نَبِيًّا',
        reason: locale,
      );
    }
  });

  test('third morning adhkar batch cites exact matching narrations', () {
    for (final locale in const ['ru', 'tg', 'uz', 'en']) {
      Map<String, dynamic> load(String id) =>
          jsonDecode(
                File(
                  'assets/content/$locale/duas/items/$id.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;

      final dominion = load('morning_dominion_full');
      final blessings = load('morning_blessings_acknowledgment');
      final surahs = load('morning_three_surahs');
      final creationPraise = load('morning_creation_praise');

      expect(dominion['source'] as String, contains('2723b'), reason: locale);
      expect(blessings['source'] as String, contains('861'), reason: locale);
      expect(
        creationPraise['source'] as String,
        contains('2726a'),
        reason: locale,
      );
      expect(creationPraise['repeat'], 3, reason: locale);

      final surahEntries = surahs['entries'] as List<dynamic>;
      expect(surahEntries, hasLength(3), reason: locale);
      for (final rawEntry in surahEntries) {
        final entry = rawEntry as Map<String, dynamic>;
        expect(entry['source'] as String, contains('5082'), reason: locale);
        expect(entry['source'] as String, contains('3575'), reason: locale);
        expect(entry['repeat'], 3, reason: locale);
      }
    }
  });

  test('remaining morning and evening adhkar sources match their texts', () {
    for (final locale in const ['ru', 'tg', 'uz', 'en']) {
      Map<String, dynamic> load(String id) =>
          jsonDecode(
                File(
                  'assets/content/$locale/duas/items/$id.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;

      expect(
        load('evening_dominion_full')['source'] as String,
        contains('2723a'),
      );
      expect(
        load('evening_blessings_acknowledgment')['source'] as String,
        contains('861'),
      );
      expect(
        load('evening_creation_protection')['source'] as String,
        contains('3604b'),
      );
      expect(load('evening_creation_protection')['repeat'], 3);
      expect(
        load('last_two_ayahs_baqarah')['source'] as String,
        contains('5009'),
      );

      final general = load('general_world_hereafter_good');
      final entry =
          (general['entries'] as List<dynamic>).single as Map<String, dynamic>;
      expect(entry['arabic'] as String, startsWith('رَبَّنَا'));
      expect(entry['arabic'] as String, isNot(startsWith('اللَّهُمَّ')));

      final surahs = load('evening_three_surahs')['entries'] as List<dynamic>;
      expect(surahs, hasLength(3));
      for (final rawEntry in surahs) {
        final entry = rawEntry as Map<String, dynamic>;
        expect(entry['source'] as String, contains('5082'));
        expect(entry['source'] as String, contains('3575'));
      }
    }
  });

  test('catalog titleFor respects section context for calamity_dua', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/catalog.json',
    );
    final catalog = DuasCatalog.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(
      catalog.titleFor('calamity_dua', sectionId: 'trials'),
      'Награда при испытании и лучшее возмещение',
    );
    expect(
      catalog.titleFor('calamity_dua', sectionId: 'illness_healing'),
      'При бедствии или утрате',
    );
  });

  test('DuaDetailRouteArgs parses string legacy arguments', () {
    final args = DuaDetailRouteArgs.parse('test_id');
    expect(args?.itemId, 'test_id');
  });
}
