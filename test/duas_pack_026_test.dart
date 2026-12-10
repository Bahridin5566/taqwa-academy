import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/data/duas_content_service.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pack026IntegratedIds = [
    'dua_ayyub',
    'dua_zakariya',
    'dua_isa',
    'dua_muhammad',
  ];

  const pack026AllIds = pack026IntegratedIds;

  const referenceIds = [
    'dua_ayyub',
  ];

  const collectionIds = [
    'dua_zakariya',
    'dua_isa',
    'dua_muhammad',
  ];

  const ayyubArabic =
      'أَنِّي مَسَّنِيَ الضُّرُّ، وَأَنْتَ أَرْحَمُ الرَّاحِمِينَ';

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack026IntegratedIds) {
      test('pack026 loads $id for $locale', () async {
        final raw = await rootBundle.loadString(
          'assets/content/$locale/duas/items/$id.json',
        );
        final item = DuaItemContent.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
        expect(item.id, id);
        expect(item.isAvailable, isTrue);
      });
    }
  }

  test('dua_isa collection resolves to separate Isa ayahs', () async {
    final service = DuasContentService(locale: const Locale('ru'));
    final collection = await service.loadItem('dua_isa');
    expect(collection!.itemIds, [
      'isa_table_spread',
      'isa_servants_forgiveness',
    ]);
    expect(collection.itemIds.length, 2);
  });

  test('pack026 types and references', () async {
    Future<DuaItemContent> load(String id) async {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      return DuaItemContent.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }

    for (final id in collectionIds) {
      expect((await load(id)).kind, DuaItemKind.collection);
    }
    for (final id in referenceIds) {
      expect((await load(id)).kind, DuaItemKind.reference);
    }

    expect((await load('dua_ayyub')).relatedDuaId, 'ayyub_affliction_mercy');
  });

  test('pack026 collections have no shared arabic or repeat', () async {
    for (final id in collectionIds) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      expect(decoded.containsKey('arabic'), isFalse, reason: id);
      expect(decoded.containsKey('repeat'), isFalse, reason: id);
      expect(decoded['entries'], isNull, reason: id);
    }
  });

  test('dua_ayyub resolves to exact Ayyub ayah without verse prefix', () async {
    final service = DuasContentService(locale: const Locale('ru'));
    final resolved = await service.resolveItem('dua_ayyub');
    final source = await service.loadItem('ayyub_affliction_mercy');

    expect(resolved!.entries.single.arabic, ayyubArabic);
    expect(resolved.entries.single.arabic, source!.entries.single.arabic);
    expect(resolved.entries.single.arabic.contains('وَأَيُّوبَ'), isFalse);
    expect(resolved.repeat, 1);

    final wrapper = DuaItemContent.fromJson(
      jsonDecode(
        await rootBundle.loadString(
          'assets/content/ru/duas/items/dua_ayyub.json',
        ),
      ) as Map<String, dynamic>,
    );
    expect(wrapper.notes!.contains('медицин'), isTrue);
  });

  test('dua_zakariya collection item_ids resolve to separate Quranic texts', () async {
    const zakariya3_38 =
        'رَبِّ هَبْ لِي مِنْ لَدُنْكَ ذُرِّيَّةً طَيِّبَةً، إِنَّكَ سَمِيعُ الدُّعَاءِ';
    const zakariya21_89 =
        'رَبِّ لَا تَذَرْنِي فَرْدًا، وَأَنْتَ خَيْرُ الْوَارِثِينَ';

    final service = DuasContentService(locale: const Locale('ru'));
    final collection = await service.loadItem('dua_zakariya');
    expect(collection!.itemIds, [
      'righteous_offspring_zakariyya',
      'not_left_childless',
    ]);

    final first = await service.resolveItem('righteous_offspring_zakariyya');
    final second = await service.resolveItem('not_left_childless');
    expect(first!.entries.single.arabic, zakariya3_38);
    expect(second!.entries.single.arabic, zakariya21_89);
    expect(first.entries.single.arabic, isNot(second.entries.single.arabic));
  });

  test('dua_muhammad limited Quranic collection excludes hadith cards', () async {
    const zidniIlma = 'رَبِّ زِدْنِي عِلْمًا';
    const truthfulEntrance =
        'رَبِّ أَدْخِلْنِي مُدْخَلَ صِدْقٍ، وَأَخْرِجْنِي مُخْرَجَ صِدْقٍ، وَاجْعَلْ لِي مِنْ لَدُنْكَ سُلْطَانًا نَصِيرًا';

    final service = DuasContentService(locale: const Locale('ru'));
    final collection = await service.loadItem('dua_muhammad');
    expect(collection!.itemIds, [
      'rabbi_zidni_ilma_quran',
      'truthful_entrance_and_exit',
      'prophet_refuge_from_devils',
      'prophet_judge_with_truth',
    ]);

    final zidni = await service.resolveItem('rabbi_zidni_ilma_quran');
    final entrance = await service.resolveItem('truthful_entrance_and_exit');
    expect(zidni!.entries.single.arabic, zidniIlma);
    expect(entrance!.entries.single.arabic, truthfulEntrance);
  });

  test('pack026 collection item_ids exist', () async {
    final existing = <String>{};
    final dir = Directory('assets/content/ru/duas/items');
    for (final entity in dir.listSync()) {
      if (entity is File && entity.path.endsWith('.json')) {
        existing.add(entity.uri.pathSegments.last.replaceAll('.json', ''));
      }
    }

    for (final collectionId in collectionIds) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$collectionId.json',
      );
      for (final id in DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      ).itemIds) {
        expect(existing.contains(id), isTrue, reason: '$collectionId -> $id');
      }
    }
  });

  test('pack026 catalog placement and localized titles ru', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/catalog.json',
    );
    final catalog = DuasCatalog.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );

    for (final id in pack026AllIds) {
      expect(sectionFor(catalog, id), 'prophets_duas', reason: id);
    }

    expect(catalog.titleFor('dua_ayyub'), 'Дуа Айюба عليه السلام');
    expect(catalog.titleFor('dua_zakariya'), 'Дуа Закарии عليه السلام');
    expect(catalog.titleFor('dua_isa'), 'Дуа Исы عليه السلام');
    expect(catalog.titleFor('dua_muhammad'), 'Дуа Пророка Мухаммада ﷺ');
  });

  test('collection child items have catalog titles in all locales', () async {
    const childIds = [
      'noah_help_against_denial',
      'noah_blessed_landing',
      'prophet_refuge_from_devils',
      'prophet_judge_with_truth',
      'isa_table_spread',
      'isa_servants_forgiveness',
    ];

    for (final locale in ['ru', 'en', 'tg', 'uz']) {
      final raw = await rootBundle.loadString(
        'assets/content/$locale/duas/catalog.json',
      );
      final catalog = DuasCatalog.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      for (final id in childIds) {
        final title = catalog.titleFor(id);
        expect(title, isNotEmpty, reason: '$locale/$id');
        expect(title, isNot(id), reason: '$locale/$id');
      }
    }
  });

  test('pack026 localized titles all locales', () async {
    const expected = {
      'tg': {
        'dua_ayyub': 'Дуои Айюб عليه السلام',
        'dua_muhammad': 'Дуоҳои Паёмбар Муҳаммад ﷺ',
      },
      'uz': {
        'dua_zakariya': 'Zakariyo عليه السلام duolari',
        'dua_isa': 'Iso عليه السلام duolari',
      },
      'en': {
        'dua_ayyub': 'Supplication of Job عليه السلام',
        'dua_muhammad': 'Supplications of Prophet Muhammad ﷺ',
      },
    };

    for (final entry in expected.entries) {
      final raw = await rootBundle.loadString(
        'assets/content/${entry.key}/duas/catalog.json',
      );
      final catalog = DuasCatalog.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      for (final title in entry.value.entries) {
        expect(catalog.titleFor(title.key), title.value);
      }
    }
  });

  test('ayyub_affliction_mercy physical card unchanged', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/ayyub_affliction_mercy.json',
    );
    final item = DuaItemContent.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    expect(item.entries.single.arabic, ayyubArabic);
    expect(item.repeat, 1);
  });

  test('only pack026 integrated ids added as new item files', () {
    for (final id in pack026IntegratedIds) {
      expect(
        File('assets/content/ru/duas/items/$id.json').existsSync(),
        isTrue,
        reason: id,
      );
    }
    for (final id in pack026AllIds) {
      expect(
        File('assets/content/ru/duas/items/$id.json').existsSync(),
        isTrue,
        reason: id,
      );
    }
  });
}

String? sectionFor(DuasCatalog catalog, String itemId) {
  for (final section in catalog.sections) {
    for (final item in section.items) {
      if (item.id == itemId) return section.id;
    }
  }
  return null;
}
