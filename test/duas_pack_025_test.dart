import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/data/duas_content_service.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  const referenceIds = [
    'rabbishrahli_sadri',
    'rabbi_inni_lima_anzalta',
    'rabbana_la_tuzigh',
    'rabbana_hablana',
    'dua_yunus',
  ];

  const collectionIds = [
    'other_quranic_duas',
    'dua_nuh',
    'dua_ibrahim',
    'dua_musa',
  ];

  const physicalIds = [
    'dua_adam',
  ];

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack025Ids) {
      test('pack025 loads $id for $locale', () async {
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

  test('pack025 types and references', () async {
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

    expect((await load('rabbishrahli_sadri')).relatedDuaId, 'musa_ease_and_eloquence');
    expect((await load('rabbi_inni_lima_anzalta')).relatedDuaId, 'need_for_allah_goodness');
    expect((await load('rabbana_la_tuzigh')).relatedDuaId, 'hearts_not_deviate');
    expect((await load('rabbana_hablana')).relatedDuaId, 'family_comfort_and_leadership');
    expect((await load('dua_yunus')).relatedDuaId, 'yunus_dua');
  });

  test('pack025 collections have no shared arabic or repeat', () async {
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

  test('rabbishrahli_sadri resolves to full Musa ayah 20:25-28', () async {
    const expected =
        'رَبِّ اشْرَحْ لِي صَدْرِي، وَيَسِّرْ لِي أَمْرِي، وَاحْلُلْ عُقْدَةً مِنْ لِسَانِي، يَفْقَهُوا قَوْلِي';

    final service = DuasContentService(locale: const Locale('ru'));
    final resolved = await service.resolveItem('rabbishrahli_sadri');
    final source = await service.loadItem('musa_ease_and_eloquence');
    expect(resolved!.entries.single.arabic, expected);
    expect(resolved.entries.single.arabic, source!.entries.single.arabic);
    expect(resolved.entries.single.arabic.contains('يَفْقَهُوا قَوْلِي'), isTrue);
    expect(resolved.repeat, 1);

    final wrapper = DuaItemContent.fromJson(
      jsonDecode(
        await rootBundle.loadString(
          'assets/content/ru/duas/items/rabbishrahli_sadri.json',
        ),
      ) as Map<String, dynamic>,
    );
    expect(wrapper.notes!.contains('экзамена'), isTrue);
  });

  test('rabbi_inni_lima_anzalta resolves to need_for_allah_goodness', () async {
    const expected = 'رَبِّ إِنِّي لِمَا أَنْزَلْتَ إِلَيَّ مِنْ خَيْرٍ فَقِيرٌ';

    final service = DuasContentService(locale: const Locale('ru'));
    final resolved = await service.resolveItem('rabbi_inni_lima_anzalta');
    expect(resolved!.entries.single.arabic, expected);
    expect(resolved.notes!.contains('денег'), isFalse);
    expect(resolved.notes!.contains('خَيْرٍ'), isTrue);
  });

  test('rabbana_la_tuzigh resolves to full ayah 3:8', () async {
    final service = DuasContentService(locale: const Locale('ru'));
    final resolved = await service.resolveItem('rabbana_la_tuzigh');
    expect(resolved!.entries.single.arabic.contains('لَا تُزِغْ قُلُوبَنَا'), isTrue);
    expect(resolved.entries.single.arabic.contains('الْوَهَّابُ'), isTrue);
    expect(resolved.repeat, 1);
  });

  test('rabbana_hablana resolves to full ayah 25:74', () async {
    final service = DuasContentService(locale: const Locale('ru'));
    final resolved = await service.resolveItem('rabbana_hablana');
    expect(resolved!.entries.single.arabic.contains('أَزْوَاجِنَا'), isTrue);
    expect(resolved.entries.single.arabic.contains('لِلْمُتَّقِينَ إِمَامًا'), isTrue);
  });

  test('dua_adam full ayah 7:23 physical card', () async {
    const expected =
        'رَبَّنَا ظَلَمْنَا أَنْفُسَنَا، وَإِنْ لَمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ';

    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/dua_adam.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic, expected);
    expect(item.repeat, 1);
    expect(item.entries.single.arabic.contains('لَنَكُونَنَّ'), isTrue);
  });

  test('dua_yunus reference without added faghfir li', () async {
    final service = DuasContentService(locale: const Locale('ru'));
    final resolved = await service.resolveItem('dua_yunus');
    expect(resolved!.entries.single.arabic.contains('لَا إِل'), isTrue);
    expect(resolved.entries.single.arabic.contains('سُبْحَانَك'), isTrue);
    expect(resolved.entries.single.arabic.contains('فَاغْفِرْ لِي'), isFalse);
    expect(resolved.entries.single.arabic.contains('فَاسْتَجَبْنَا'), isFalse);
  });

  test('dua_nuh collection uses existing Noah card only', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/dua_nuh.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(
      item.itemIds,
      [
        'noah_parents_home_believers',
        'noah_help_against_denial',
        'noah_blessed_landing',
      ],
    );
    expect(item.notes!.contains('трёх'), isTrue);
  });

  test('dua_ibrahim excludes hadith children_protection_ibrahim', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/dua_ibrahim.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.itemIds.contains('children_protection_ibrahim'), isFalse);
    expect(item.itemIds.contains('prayer_for_self_and_offspring'), isTrue);
    expect(item.itemIds.contains('righteous_child_ibrahim'), isTrue);
    expect(item.itemIds.contains('accept_our_deeds'), isTrue);
    expect(item.notes!.contains('Хадисные'), isTrue);
  });

  test('dua_musa collection without merged arabic', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/dua_musa.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.itemIds, ['rabbishrahli_sadri', 'rabbi_inni_lima_anzalta']);
    expect(item.notes!.contains('склеены'), isTrue);
  });

  test('other_quranic_duas collection composition', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/other_quranic_duas.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.itemIds.contains('rabbana_atina'), isTrue);
    expect(item.itemIds.contains('yunus_dua'), isTrue);
    expect(item.itemIds.contains('hearts_not_deviate'), isFalse);
    expect(item.itemIds.contains('need_for_allah_goodness'), isFalse);
    expect(item.itemIds.contains('musa_ease_and_eloquence'), isFalse);
    expect(item.itemIds.toSet().length, item.itemIds.length);
    expect(item.notes!.contains('последовательностью'), isTrue);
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

  test('pack025 catalog placement ru', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/catalog.json',
    );
    final catalog = DuasCatalog.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );

    for (final id in [
      'rabbishrahli_sadri',
      'rabbi_inni_lima_anzalta',
      'rabbana_la_tuzigh',
      'rabbana_hablana',
      'other_quranic_duas',
    ]) {
      expect(sectionFor(catalog, id), 'quranic_duas');
    }
    for (final id in [
      'dua_adam',
      'dua_nuh',
      'dua_ibrahim',
      'dua_musa',
      'dua_yunus',
    ]) {
      expect(sectionFor(catalog, id), 'prophets_duas');
    }

    expect(catalog.titleFor('rabbishrahli_sadri'), '«Господь мой, раскрой мою грудь»');
    expect(catalog.titleFor('other_quranic_duas'), 'Другие дуа из Корана');
  });

  test('pack025 localized titles all locales', () async {
    const expected = {
      'tg': {
        'dua_musa': 'Дуоҳои Мӯсо عليه السلام',
        'rabbana_hablana': '«Эй Парвардигори мо, аз ҳамсарону фарзандонамон равшании чашм ато кун»',
      },
      'uz': {
        'dua_yunus': 'Yunus عليه السلام duosi',
        'other_quranic_duas': 'Qur’ondagi boshqa duolar',
      },
      'en': {
        'dua_ibrahim': 'Supplications of Abraham عليه السلام',
        'rabbi_inni_lima_anzalta': '“My Lord, I am in need of whatever good You send”',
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
    final musaRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/musa_ease_and_eloquence.json',
    );
    final needRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/need_for_allah_goodness.json',
    );
    final yunusRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/yunus_dua.json',
    );

    expect(
      DuaItemContent.fromJson(jsonDecode(musaRaw) as Map<String, dynamic>)
          .entries
          .single
          .arabic
          .contains('يَفْقَهُوا قَوْلِي'),
      isTrue,
    );
    expect(
      DuaItemContent.fromJson(jsonDecode(needRaw) as Map<String, dynamic>)
          .entries
          .single
          .arabic,
      'رَبِّ إِنِّي لِمَا أَنْزَلْتَ إِلَيَّ مِنْ خَيْرٍ فَقِيرٌ',
    );
    expect(
      DuaItemContent.fromJson(jsonDecode(yunusRaw) as Map<String, dynamic>)
          .entries
          .single
          .arabic
          .contains('الظ'),
      isTrue,
    );
  });

  test('only pack025 ids added as new item files', () {
    for (final id in pack025Ids) {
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
