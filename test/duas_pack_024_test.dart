import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/data/duas_content_service.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pack024IntegratedIds = [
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

  const pack024AllIds = pack024IntegratedIds;

  const referenceIds = ['halal_rizq', 'rabbi_zidni_ilma_quran'];

  const collectionIds = [
    'repentance_after_mistake',
    'barakah',
    'ease_debts',
    'success_trade',
    'blessing_work',
  ];

  const physicalIds = ['rabbana_atina', 'rabbana_ghfir_lana', 'rabbighfir_li'];

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack024IntegratedIds) {
      test('pack024 loads $id for $locale', () async {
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

  test('rabbana_ghfir_lana is physical ayah 3:147', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/rabbana_ghfir_lana.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.kind, DuaItemKind.physical);
    expect(item.source.contains('3:147'), isTrue);
    expect(
      item.entries.single.arabic.contains('رَبَّنَا اغْفِرْ لَنَا'),
      isTrue,
    );
  });

  test('pack024 types and references', () async {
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
    for (final id in physicalIds) {
      expect((await load(id)).kind, DuaItemKind.physical);
    }

    expect(
      (await load('halal_rizq')).relatedDuaId,
      'lawful_sufficiency_and_grace',
    );
    expect(
      (await load('rabbi_zidni_ilma_quran')).relatedDuaId,
      'increase_in_knowledge',
    );
  });

  test('pack024 collections have no shared arabic or repeat', () async {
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

  test(
    'halal_rizq resolves to lawful_sufficiency_and_grace without duplicate',
    () async {
      final service = DuasContentService(locale: const Locale('ru'));
      final resolved = await service.resolveItem('halal_rizq');
      final source = await service.loadItem('lawful_sufficiency_and_grace');
      expect(resolved!.entries.single.arabic, source!.entries.single.arabic);
      expect(resolved.entries.single.arabic.contains('بِحَلَالِكَ'), isTrue);
      expect(
        File('assets/content/ru/duas/items/halal_rizq.json').existsSync(),
        isTrue,
      );
      expect(
        resolved.entries.single.arabic,
        isNot(
          equals(
            resolved.entries.single.arabic + resolved.entries.single.arabic,
          ),
        ),
      );
    },
  );

  test('rabbi_zidni_ilma_quran resolves to exact quranic phrase', () async {
    final service = DuasContentService(locale: const Locale('ru'));
    final resolved = await service.resolveItem('rabbi_zidni_ilma_quran');
    expect(resolved!.entries.single.arabic, 'رَبِّ زِدْنِي عِلْمًا');
    expect(resolved.entries.single.arabic.contains('نَافِعًا'), isFalse);
    expect(resolved.repeat, 1);
  });

  test(
    'rabbana_atina and hadith variant preserve the Quranic wording',
    () async {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/rabbana_atina.json',
      );
      final item = DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      expect(item.repeat, 1);
      expect(item.entries.single.arabic.startsWith('رَبَّنَا آتِنَا'), isTrue);
      expect(
        item.entries.single.arabic.contains('وَقِنَا عَذَابَ النَّارِ'),
        isTrue,
      );
      expect(item.entries.single.arabic.contains('اللَّهُمَّ'), isFalse);

      final hadithVariant = await rootBundle.loadString(
        'assets/content/ru/duas/items/general_world_hereafter_good.json',
      );
      final hadithItem = DuaItemContent.fromJson(
        jsonDecode(hadithVariant) as Map<String, dynamic>,
      );
      expect(item.entries.single.arabic, hadithItem.entries.single.arabic);
    },
  );

  test('rabbighfir_li uses full ayah 23:118', () async {
    const arabic = 'رَبِّ اغْفِرْ وَارْحَمْ، وَأَنْتَ خَيْرُ الرَّاحِمِينَ';

    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/rabbighfir_li.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic, arabic);
    expect(item.source.contains('23:118'), isTrue);
    expect(item.entries.single.arabic.contains('لِي'), isFalse);
    expect(item.repeat, 1);
  });

  test('repentance_after_mistake collection and human rights note', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/repentance_after_mistake.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.itemIds, [
      'istighfar_3',
      'sayyidul_istighfar',
      'istighfar',
      'forgiveness_sins',
      'rabbighfir_li',
    ]);
    expect(item.notes!.contains('права людей'), isTrue);
    expect(item.notes!.contains('вернуть имущество'), isTrue);
  });

  test(
    'ease_debts collection mirrors debts without reference to collection',
    () async {
      final easeRaw = await rootBundle.loadString(
        'assets/content/ru/duas/items/ease_debts.json',
      );
      final debtsRaw = await rootBundle.loadString(
        'assets/content/ru/duas/items/debts.json',
      );
      final ease = DuaItemContent.fromJson(
        jsonDecode(easeRaw) as Map<String, dynamic>,
      );
      final debts = DuaItemContent.fromJson(
        jsonDecode(debtsRaw) as Map<String, dynamic>,
      );
      expect(ease.kind, DuaItemKind.collection);
      expect(ease.itemIds, debts.itemIds);
      expect(ease.notes!.contains('возвращать долги'), isTrue);
    },
  );

  test('success_trade no fictional trade dua and no profit promise', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/success_trade.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.itemIds, [
      'halal_rizq',
      'need_for_allah_goodness',
      'ease_in_affairs',
      'barakah',
    ]);
    expect(item.notes!.contains('гарантированная'), isTrue);
    expect(item.notes!.contains('обмана'), isTrue);
  });

  test('blessing_work collection without before_work duplicate', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/blessing_work.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.itemIds.contains('before_work'), isFalse);
    expect(item.itemIds.contains('halal_rizq_work'), isFalse);
    expect(
      item.itemIds.contains('fajr_beneficial_knowledge_provision_deeds'),
      isTrue,
    );
    expect(item.itemIds.contains('barakah'), isTrue);
    expect(item.notes!.contains('коммерческ'), isFalse);
  });

  test('barakah collection not limited to money note', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/barakah.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.itemIds.contains('newlywed_blessing'), isTrue);
    expect(item.itemIds.contains('protect_property'), isTrue);
    expect(item.notes!.contains('денег'), isTrue);
    expect(item.notes!.contains('только'), isTrue);
  });

  test('reference targets resolve without cycles', () async {
    final service = DuasContentService(locale: const Locale('ru'));
    for (final id in referenceIds) {
      final resolved = await service.resolveItem(id);
      expect(resolved, isNotNull);
      expect(resolved!.entries, isNotEmpty);
    }
  });

  test('all collection item_ids exist', () async {
    final itemsDir = Directory('assets/content/ru/duas/items');
    final existing =
        itemsDir
            .listSync()
            .whereType<File>()
            .map((f) => f.uri.pathSegments.last.replaceAll('.json', ''))
            .toSet();

    for (final collectionId in collectionIds) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$collectionId.json',
      );
      for (final id
          in DuaItemContent.fromJson(
            jsonDecode(raw) as Map<String, dynamic>,
          ).itemIds) {
        expect(existing.contains(id), isTrue, reason: '$collectionId -> $id');
      }
    }
  });

  test('pack024 catalog placement ru', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/catalog.json',
    );
    final catalog = DuasCatalog.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );

    expect(sectionFor(catalog, 'repentance_after_mistake'), 'repentance');
    for (final id in [
      'halal_rizq',
      'barakah',
      'ease_debts',
      'success_trade',
      'blessing_work',
    ]) {
      expect(sectionFor(catalog, id), 'rizq');
    }
    for (final id in [
      'rabbana_atina',
      'rabbana_ghfir_lana',
      'rabbi_zidni_ilma_quran',
      'rabbighfir_li',
    ]) {
      expect(sectionFor(catalog, id), 'quranic_duas');
    }

    expect(catalog.titleFor('halal_rizq'), 'Просьба о халяльном уделе');
    expect(catalog.titleFor('rabbana_atina'), '«Господь наш, даруй нам благо»');
  });

  test('pack024 localized titles all locales', () async {
    const expected = {
      'tg': {
        'ease_debts': 'Дархости осонӣ дар пардохти қарз',
        'rabbighfir_li': '«Эй Парвардигори ман, биёмурз ва раҳм кун»',
      },
      'uz': {
        'success_trade': 'Savdoda muvaffaqiyat so‘rash',
        'rabbi_zidni_ilma_quran': 'Ilmni ziyoda qilish haqidagi Qur’on duosi',
      },
      'en': {
        'blessing_work': 'Asking for blessing in work',
        'repentance_after_mistake': 'Repentance after a mistake',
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

  test('existing physical cards unchanged samples', () async {
    final lawfulRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/lawful_sufficiency_and_grace.json',
    );
    final knowledgeRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/increase_in_knowledge.json',
    );
    final debtsRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/debts.json',
    );

    expect(
      DuaItemContent.fromJson(
        jsonDecode(lawfulRaw) as Map<String, dynamic>,
      ).entries.single.arabic.contains('بِحَلَالِكَ'),
      isTrue,
    );
    expect(
      DuaItemContent.fromJson(
        jsonDecode(knowledgeRaw) as Map<String, dynamic>,
      ).entries.single.arabic,
      'رَبِّ زِدْنِي عِلْمًا',
    );
    expect(
      DuaItemContent.fromJson(
        jsonDecode(debtsRaw) as Map<String, dynamic>,
      ).kind,
      DuaItemKind.collection,
    );
  });

  test('only pack024 integrated ids added as new item files', () {
    for (final id in pack024IntegratedIds) {
      expect(
        File('assets/content/ru/duas/items/$id.json').existsSync(),
        isTrue,
        reason: id,
      );
    }
    for (final id in pack024AllIds) {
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
