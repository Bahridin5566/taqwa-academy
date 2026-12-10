import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/data/duas_content_service.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pack021Ids = [
    'after_wudu',
    'entering_mosque',
    'leaving_mosque',
    'adhan_response',
    'after_adhan',
    'between_adhan_iqamah',
    'iqamah_started',
    'straighten_rows',
    'opening_takbir',
    'opening_supplication',
  ];

  const pack021NewWrapperIds = [
    'adhan_response',
    'between_adhan_iqamah',
    'opening_supplication',
  ];

  const pack021PhysicalIds = [
    'after_wudu',
    'entering_mosque',
    'leaving_mosque',
    'after_adhan',
    'iqamah_started',
    'straighten_rows',
    'opening_takbir',
  ];

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in [
      ...pack021PhysicalIds,
      ...pack021NewWrapperIds,
    ]) {
      test('pack021 loads $id for $locale', () async {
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

  test('straighten_rows is an instruction card', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/straighten_rows.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.kind, DuaItemKind.physical);
    expect(item.entries.single.kind, DuaEntryKind.instruction);
    expect(
      item.entries.single.arabic.contains('سَوُّوا صُفُوفَكُمْ'),
      isTrue,
    );
  });

  test('pack021 types and links', () async {
    Future<DuaItemContent> load(String id) async {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      return DuaItemContent.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }

    expect((await load('adhan_response')).kind, DuaItemKind.collection);
    expect((await load('between_adhan_iqamah')).kind, DuaItemKind.collection);
    expect((await load('iqamah_started')).kind, DuaItemKind.physical);
    expect((await load('opening_takbir')).kind, DuaItemKind.physical);
    expect((await load('opening_supplication')).kind, DuaItemKind.reference);

    expect((await load('adhan_response')).itemIds, ['during_adhan']);
    expect((await load('between_adhan_iqamah')).itemIds, ['after_adhan']);
    expect((await load('iqamah_started')).entries.single.kind, DuaEntryKind.instruction);
    expect((await load('opening_takbir')).entries.single.arabic, 'اللَّهُ أَكْبَرُ');
    expect(
      (await load('opening_supplication')).relatedDuaId,
      'prayer_opening_praise',
    );
  });

  test('pack021 collections have no shared arabic or repeat', () async {
    for (final id in ['adhan_response', 'between_adhan_iqamah']) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      expect(decoded.containsKey('arabic'), isFalse, reason: id);
      expect(decoded.containsKey('repeat'), isFalse, reason: id);
      expect(decoded['entries'], isNull, reason: id);
    }
  });

  test('adhan_response does not merge with after_adhan', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/adhan_response.json',
    );
    final ids = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    ).itemIds;
    expect(ids, ['during_adhan']);
    expect(ids.contains('after_adhan'), isFalse);
  });

  test('between_adhan_iqamah does not merge adhan response', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/between_adhan_iqamah.json',
    );
    final ids = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    ).itemIds;
    expect(ids, ['after_adhan']);
    expect(ids.contains('during_adhan'), isFalse);
    expect(ids.contains('adhan_response'), isFalse);
  });

  test('opening supplication variants stay separate', () async {
    final praiseRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/prayer_opening_praise.json',
    );
    final purificationRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/prayer_opening_purification.json',
    );
    final praise = DuaItemContent.fromJson(
      jsonDecode(praiseRaw) as Map<String, dynamic>,
    );
    final purification = DuaItemContent.fromJson(
      jsonDecode(purificationRaw) as Map<String, dynamic>,
    );
    expect(
      praise.entries.single.arabic.contains('سُبْحَانَكَ اللَّهُمَّ'),
      isTrue,
    );
    expect(
      purification.entries.single.arabic.contains('اللَّهُمَّ بَاعِدْ'),
      isTrue,
    );
    expect(praise.entries.single.arabic, isNot(purification.entries.single.arabic));

    final openingRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/opening_supplication.json',
    );
    final opening = DuaItemContent.fromJson(
      jsonDecode(openingRaw) as Map<String, dynamic>,
    );
    expect(opening.relatedDuaId, 'prayer_opening_praise');
    expect(opening.relatedDuaId, isNot('prayer_opening_purification'));
  });

  test('opening_supplication resolves to subhanaka variant', () async {
    final service = DuasContentService(locale: const Locale('ru'));
    final resolved = await service.resolveItem('opening_supplication');
    expect(resolved, isNotNull);
    expect(
      resolved!.entries.single.arabic.contains('سُبْحَانَكَ اللَّهُمَّ'),
      isTrue,
    );
    expect(resolved.entries.single.arabic.contains('وَجَّهْتُ وَجْهِي'), isFalse);
    expect(resolved.entries.single.arabic.contains('اللَّهُمَّ بَاعِدْ'), isFalse);
  });

  test('iqamah_started is editorial instruction not adhan duplicate', () async {
    final service = DuasContentService(locale: const Locale('ru'));
    final resolved = await service.resolveItem('iqamah_started');
    final duringAdhan = await service.loadItem('during_adhan');
    expect(resolved!.entries.length, 1);
    expect(resolved.entries.single.kind, DuaEntryKind.instruction);
    expect(resolved.entries.single.arabic, isEmpty);
    expect(duringAdhan!.entries.length, 2);
  });

  test('physical cards unchanged arabic samples', () async {
    final afterWuduRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_wudu.json',
    );
    final afterWudu = DuaItemContent.fromJson(
      jsonDecode(afterWuduRaw) as Map<String, dynamic>,
    );
    expect(
      afterWudu.entries.single.arabic.startsWith('أَشْهَدُ أَنْ لَا إِلَهَ'),
      isTrue,
    );

    final enteringRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/entering_mosque.json',
    );
    final entering = DuaItemContent.fromJson(
      jsonDecode(enteringRaw) as Map<String, dynamic>,
    );
    expect(
      entering.entries.single.arabic,
      'اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
    );

    final leavingRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/leaving_mosque.json',
    );
    final leaving = DuaItemContent.fromJson(
      jsonDecode(leavingRaw) as Map<String, dynamic>,
    );
    expect(
      leaving.entries.single.arabic,
      'اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ',
    );

    final afterAdhanRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_adhan.json',
    );
    final afterAdhan = DuaItemContent.fromJson(
      jsonDecode(afterAdhanRaw) as Map<String, dynamic>,
    );
    expect(
      afterAdhan.entries.single.arabic.startsWith('اللَّهُمَّ رَبَّ هَذِهِ'),
      isTrue,
    );
  });

  test('entering and leaving mosque stay separate', () async {
    final enteringRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/entering_mosque.json',
    );
    final leavingRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/leaving_mosque.json',
    );
    final entering = DuaItemContent.fromJson(
      jsonDecode(enteringRaw) as Map<String, dynamic>,
    );
    final leaving = DuaItemContent.fromJson(
      jsonDecode(leavingRaw) as Map<String, dynamic>,
    );
    expect(entering.entries.single.arabic, isNot(leaving.entries.single.arabic));
  });

  test('after_wudu not merged with mosque entry', () async {
    final afterWuduRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_wudu.json',
    );
    final enteringRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/entering_mosque.json',
    );
    final afterWudu = DuaItemContent.fromJson(
      jsonDecode(afterWuduRaw) as Map<String, dynamic>,
    );
    final entering = DuaItemContent.fromJson(
      jsonDecode(enteringRaw) as Map<String, dynamic>,
    );
    expect(afterWudu.entries.single.arabic, isNot(entering.entries.single.arabic));
  });

  test('reference targets resolve without cycles', () async {
    final service = DuasContentService(locale: const Locale('ru'));
    for (final id in [
      'opening_supplication',
    ]) {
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

    for (final collectionId in ['adhan_response', 'between_adhan_iqamah']) {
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

  test('pack021 catalog placement and order ru', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/catalog.json',
    );
    final catalog = DuasCatalog.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );

    final section = catalog.sections.firstWhere((s) => s.id == 'prayer_mosque');
    final ids = section.items.map((item) => item.id).toList();

    for (final id in pack021Ids) {
      expect(ids.contains(id), isTrue, reason: id);
      expect(sectionFor(catalog, id), 'prayer_mosque');
    }

    expect(
      ids.indexOf('after_wudu'),
      lessThan(ids.indexOf('entering_mosque')),
    );
    expect(
      ids.indexOf('adhan_response'),
      lessThan(ids.indexOf('after_adhan')),
    );
    expect(
      ids.indexOf('between_adhan_iqamah'),
      lessThan(ids.indexOf('opening_supplication')),
    );
    expect(
      ids.indexOf('during_adhan'),
      greaterThan(ids.indexOf('adhan_response')),
    );
  });

  test('pack021 localized titles all locales', () async {
    const expected = {
      'ru': {
        'adhan_response': 'Ответ муаззину',
        'between_adhan_iqamah': 'Между азаном и икаматом',
        'opening_supplication': 'Вступительная дуа намаза',
      },
      'tg': {
        'adhan_response': 'Посух ба муаззин',
        'between_adhan_iqamah': 'Миёни азон ва иқомат',
        'opening_supplication': 'Дуои оғози намоз',
      },
      'uz': {
        'adhan_response': 'Muazzinga javob',
        'between_adhan_iqamah': 'Azon va iqomat orasida',
        'opening_supplication': 'Namoz boshidagi duo',
      },
      'en': {
        'adhan_response': 'Response to the muadhin',
        'between_adhan_iqamah': 'Between the adhan and iqamah',
        'opening_supplication': 'Opening supplication of prayer',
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

  test('pack021 wrappers did not create physical arabic duplicates', () async {
    final pack021ArabicById = <String, String>{};
    for (final id in pack021PhysicalIds) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      final item = DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      if (item.entries.single.arabic.isNotEmpty) {
        pack021ArabicById[id] = item.entries.single.arabic;
      }
    }

    for (final id in pack021NewWrapperIds) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      expect(decoded.containsKey('entries'), isFalse, reason: id);
      expect(decoded.containsKey('arabic'), isFalse, reason: id);
    }

    for (final id in pack021PhysicalIds) {
      var duplicateWrappers = 0;
      for (final wrapperId in pack021NewWrapperIds) {
        final raw = await rootBundle.loadString(
          'assets/content/ru/duas/items/$wrapperId.json',
        );
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        if (decoded['type'] == 'reference' &&
            decoded['related_dua_id'] == id &&
            wrapperId != 'opening_supplication') {
          duplicateWrappers++;
        }
      }
      expect(duplicateWrappers, 0, reason: id);
    }

    expect(
      pack021ArabicById['leaving_mosque'],
      'اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ',
    );
  });
}

String? sectionFor(DuasCatalog catalog, String itemId) {
  for (final section in catalog.sections) {
    if (section.items.any((item) => item.id == itemId)) {
      return section.id;
    }
  }
  return null;
}
