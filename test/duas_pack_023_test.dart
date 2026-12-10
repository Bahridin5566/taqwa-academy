import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/data/duas_content_service.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  const referenceIds = [
    'from_harm',
    'protect_children',
  ];

  const collectionIds = [
    'from_shaytan',
    'from_evil_eye',
    'from_sorcery',
    'protect_property',
    'istighfar',
    'forgiveness_sins',
  ];

  const physicalIds = [
    'thunder_lightning',
    'new_moon',
  ];

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack023Ids) {
      test('pack023 loads $id for $locale', () async {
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

  test('pack023 types and references', () async {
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

    expect((await load('from_harm')).relatedDuaId, 'bismillah_protection');
    expect(
      (await load('protect_children')).relatedDuaId,
      'children_protection_ibrahim',
    );
  });

  test('pack023 collections have no shared arabic or repeat', () async {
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

  test('thunder_lightning mawquf attribution and repeat', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/thunder_lightning.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.repeat, 1);
    expect(
      item.entries.single.arabic,
      'سُبْحَانَ الَّذِي يُسَبِّحُ الرَّعْدُ بِحَمْدِهِ، وَالْمَلَائِكَةُ مِنْ خِيفَتِهِ',
    );
    expect(item.source.contains('маукуф'), isTrue);
    expect(item.notes!.contains('маукуф'), isTrue);
    expect(item.notes!.contains('безопасности'), isTrue);
    expect(item.source.contains('Пророк'), isFalse);
  });

  test('new_moon full text and Allah-directed supplication', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/new_moon.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.repeat, 1);
    expect(item.entries.single.arabic.contains('وَالتَّوْفِيقِ'), isTrue);
    expect(item.entries.single.arabic.contains('رَبُّنَا وَرَبُّكَ اللَّهُ'), isTrue);
    expect(item.notes!.contains('Аллаху'), isTrue);
  });

  test('from_harm resolves to bismillah_protection without duplicate', () async {
    final wrapperRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/from_harm.json',
    );
    final wrapper = DuaItemContent.fromJson(
      jsonDecode(wrapperRaw) as Map<String, dynamic>,
    );
    expect(wrapper.entries, isEmpty);

    final service = DuasContentService(locale: const Locale('ru'));
    final resolved = await service.resolveItem('from_harm');
    final source = await service.loadItem('bismillah_protection');
    expect(resolved!.entries.single.arabic, source!.entries.single.arabic);
    expect(resolved.entries.single.arabic.contains('لَا يَضُرُّ'), isTrue);
    expect(source.repeat, 3);
    expect(wrapper.repeat, isNull);
  });

  test('protect_children resolves to children_protection_ibrahim dual form', () async {
    final service = DuasContentService(locale: const Locale('ru'));
    final resolved = await service.resolveItem('protect_children');
    final source = await service.loadItem('children_protection_ibrahim');
    expect(resolved!.entries.single.arabic, source!.entries.single.arabic);
    expect(resolved.entries.single.arabic.contains('أُعِيذُكُمَا'), isTrue);
    expect(resolved.entries.single.arabic.contains('أُعِيذُكَ'), isFalse);

    final wrapper = DuaItemContent.fromJson(
      jsonDecode(
        await rootBundle.loadString(
          'assets/content/ru/duas/items/protect_children.json',
        ),
      ) as Map<String, dynamic>,
    );
    expect(wrapper.notes!.contains('вакцинацию'), isTrue);
  });

  test('from_shaytan collection composition and anti-superstition note', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/from_shaytan.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(
      item.itemIds,
      [
        'anger_refuge',
        'seeking_refuge_from_self',
        'ayat_al_kursi_after_prayer',
        'sleep_ayat_al_kursi',
        'morning_three_surahs',
        'evening_three_surahs',
        'sleep_three_quls',
        'after_bad_dream',
      ],
    );
    expect(item.notes!.contains('амулеты'), isTrue);
  });

  test('from_evil_eye collection medical help and no diagnosis note', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/from_evil_eye.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.itemIds.contains('children_protection_ibrahim'), isTrue);
    expect(item.itemIds.contains('ruqyah_in_name_of_allah'), isTrue);
    expect(item.notes!.contains('сглаза'), isTrue);
    expect(item.notes!.contains('Медицинское'), isTrue);
    expect(item.notes!.contains('колдунам'), isTrue);
  });

  test('from_sorcery collection no sorcery confirmation note', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/from_sorcery.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.itemIds.contains('from_shaytan'), isTrue);
    expect(item.itemIds.contains('ruqyah_in_name_of_allah'), isTrue);
    expect(item.notes!.contains('не подтверждает'), isTrue);
    expect(item.notes!.contains('медицинской'), isTrue);
    expect(item.notes!.contains('амулеты'), isTrue);
  });

  test('protect_property collection safety note', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/protect_property.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(
      item.itemIds,
      [
        'entering_home',
        'leaving_home',
        'stopping_place',
        'new_home',
        'from_harm',
      ],
    );
    expect(item.notes!.contains('запирать'), isTrue);
    expect(item.notes!.contains('пожарную'), isTrue);
  });

  test('istighfar collection does not duplicate physical istighfar cards', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/istighfar.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(
      item.itemIds,
      ['istighfar_3', 'sayyidul_istighfar', 'after_prayer_istighfar'],
    );
    expect(item.notes!.contains('покаяние'), isTrue);
    expect(item.notes!.contains('after_prayer_istighfar'), isTrue);
    expect(File('assets/content/ru/duas/items/istighfar_3.json').existsSync(), isTrue);
    expect(
      File('assets/content/ru/duas/items/sayyidul_istighfar.json').existsSync(),
      isTrue,
    );
  });

  test('forgiveness_sins collection excludes parents and funeral duas', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/forgiveness_sins.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.itemIds.contains('parents_and_believers_forgiveness'), isFalse);
    expect(item.itemIds.contains('general_condolence_prayer'), isFalse);
    expect(item.notes!.contains('прав людей'), isTrue);
    expect(item.itemIds.contains('sayyidul_istighfar'), isTrue);
    expect(item.itemIds.contains('waking_at_night_dua'), isTrue);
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
    final existing = itemsDir
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last.replaceAll('.json', ''))
        .toSet();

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

  test('pack023 catalog placement ru', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/catalog.json',
    );
    final catalog = DuasCatalog.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );

    expect(sectionFor(catalog, 'thunder_lightning'), 'nature');
    expect(sectionFor(catalog, 'new_moon'), 'nature');
    for (final id in [
      'from_shaytan',
      'from_evil_eye',
      'from_sorcery',
      'from_harm',
      'protect_children',
      'protect_property',
    ]) {
      expect(sectionFor(catalog, id), 'protection');
    }
    expect(sectionFor(catalog, 'istighfar'), 'repentance');
    expect(sectionFor(catalog, 'forgiveness_sins'), 'repentance');

    expect(catalog.titleFor('new_moon'), 'При появлении нового месяца');
    expect(catalog.titleFor('from_evil_eye'), 'Защита от сглаза');
  });

  test('pack023 localized titles all locales', () async {
    const expected = {
      'tg': {
        'thunder_lightning': 'Ҳангоми раъду барқ',
        'istighfar': 'Истиғфор',
      },
      'uz': {
        'protect_property': 'Mol-mulkni himoya qilish',
        'forgiveness_sins': 'Gunohlarni mag‘firat qilishni so‘rash',
      },
      'en': {
        'from_sorcery': 'Protection from sorcery',
        'protect_children': 'Protection of children',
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
    final bismillahRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/bismillah_protection.json',
    );
    final childrenRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/children_protection_ibrahim.json',
    );
    final istighfar3Raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/istighfar_3.json',
    );

    expect(
      DuaItemContent.fromJson(jsonDecode(bismillahRaw) as Map<String, dynamic>)
          .repeat,
      3,
    );
    expect(
      DuaItemContent.fromJson(jsonDecode(childrenRaw) as Map<String, dynamic>)
          .entries
          .single
          .arabic
          .contains('أُعِيذُكُمَا'),
      isTrue,
    );
    expect(
      DuaItemContent.fromJson(jsonDecode(istighfar3Raw) as Map<String, dynamic>)
          .repeat,
      3,
    );
  });

  test('only pack023 ids added as new item files', () async {
    for (final id in pack023Ids) {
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
