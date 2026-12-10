import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pack010Ids = [
    'morning_by_your_power',
    'evening_by_your_power',
    'morning_dominion_full',
    'evening_dominion_full',
    'morning_blessings_acknowledgment',
    'evening_blessings_acknowledgment',
    'morning_three_surahs',
    'evening_three_surahs',
    'morning_creation_praise',
    'evening_creation_protection',
  ];

  const morningIds = [
    'morning_by_your_power',
    'morning_dominion_full',
    'morning_blessings_acknowledgment',
    'morning_three_surahs',
    'morning_creation_praise',
  ];

  const eveningIds = [
    'evening_by_your_power',
    'evening_dominion_full',
    'evening_blessings_acknowledgment',
    'evening_three_surahs',
    'evening_creation_protection',
  ];

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack010Ids) {
      test('pack010 loads $id for $locale', () async {
        final raw = await rootBundle.loadString(
          'assets/content/$locale/duas/items/$id.json',
        );
        final item = DuaItemContent.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
        expect(item.id, id);
        expect(item.isAvailable, isTrue);
        expect(item.entries, isNotEmpty);
        for (final entry in item.entries) {
          expect(entry.arabic, isNotEmpty);
          expect(entry.translation, isNotEmpty);
        }
        if (id == 'morning_three_surahs' || id == 'evening_three_surahs') {
          expect(item.entries.length, 3);
          for (final entry in item.entries) {
            expect(entry.repeat, 3);
            expect(entry.source, isNotEmpty);
            expect(entry.notes, isNotEmpty);
          }
        } else {
          expect(item.source, isNotEmpty);
          expect(item.notes, isNotEmpty);
        }
      });
    }
  }

  test('morning_by_your_power ends with masir not nushur', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/morning_by_your_power.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(
      arabic.contains(
        '\u0648\u064e\u0625\u0650\u0644\u064e\u064a\u0652\u0643\u064e \u0627\u0644\u0652\u0645\u064e\u0635\u0650\u064a\u0631\u064f',
      ),
      isTrue,
    );
    expect(
      arabic.contains(
        '\u0648\u064e\u0625\u0650\u0644\u064e\u064a\u0652\u0643\u064e \u0627\u0644\u0646\u0651\u064f\u0634\u064f\u0648\u0631\u064f',
      ),
      isFalse,
    );
    expect(
      arabic.startsWith(
        '\u0627\u0644\u0644\u0651\u064e\u0647\u064f\u0645\u0651\u064e \u0628\u0650\u0643\u064e \u0623\u064e\u0635\u0652\u0628\u064e\u062d\u0652\u0646\u064e\u0627',
      ),
      isTrue,
    );
    expect(item.repeat, 1);
  });

  test('evening_by_your_power ends with nushur not masir', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/evening_by_your_power.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(
      arabic.contains(
        '\u0648\u064e\u0625\u0650\u0644\u064e\u064a\u0652\u0643\u064e \u0627\u0644\u0646\u0651\u064f\u0634\u064f\u0648\u0631\u064f',
      ),
      isTrue,
    );
    expect(
      arabic.contains(
        '\u0648\u064e\u0625\u0650\u0644\u064e\u064a\u0652\u0643\u064e \u0627\u0644\u0652\u0645\u064e\u0635\u0650\u064a\u0631\u064f',
      ),
      isFalse,
    );
    expect(
      arabic.startsWith(
        '\u0627\u0644\u0644\u0651\u064e\u0647\u064f\u0645\u0651\u064e \u0628\u0650\u0643\u064e \u0623\u064e\u0645\u0652\u0633\u064e\u064a\u0652\u0646\u064e\u0627',
      ),
      isTrue,
    );
    expect(
      arabic.indexOf(
        '\u0623\u064e\u0645\u0652\u0633\u064e\u064a\u0652\u0646\u064e\u0627',
      ),
      lessThan(
        arabic.indexOf(
          '\u0623\u064e\u0635\u0652\u0628\u064e\u062d\u0652\u0646\u064e\u0627',
        ),
      ),
    );
  });

  test('morning_dominion_full full text with yawm', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/morning_dominion_full.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(
      arabic.contains(
        '\u0647\u064e\u0630\u064e\u0627 \u0627\u0644\u0652\u064a\u064e\u0648\u0652\u0645\u0650',
      ),
      isTrue,
    );
    expect(
      arabic.contains(
        '\u0647\u064e\u0630\u0650\u0647\u0650 \u0627\u0644\u0644\u0651\u064e\u064a\u0652\u0644\u064e\u0629\u0650',
      ),
      isFalse,
    );
    expect(arabic.split('\u0631\u064e\u0628\u0651\u0650').length, 4);
    expect(
      arabic
          .split(
            '\u0631\u064e\u0628\u0651\u0650 \u0623\u064e\u0639\u064f\u0648\u0630\u064f \u0628\u0650\u0643\u064e',
          )
          .length,
      3,
    );
  });

  test('evening_dominion_full full text with layla', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/evening_dominion_full.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(
      arabic.contains(
        '\u0623\u064e\u0645\u0652\u0633\u064e\u064a\u0652\u0646\u064e\u0627 \u0648\u064e\u0623\u064e\u0645\u0652\u0633\u064e\u0649 \u0627\u0644\u0652\u0645\u064f\u0644\u0652\u0643\u064f \u0644\u0650\u0644\u0651\u064e\u0647\u0650',
      ),
      isTrue,
    );
    expect(
      arabic.contains(
        '\u0647\u064e\u0630\u0650\u0647\u0650 \u0627\u0644\u0644\u0651\u064e\u064a\u0652\u0644\u064e\u0629\u0650',
      ),
      isTrue,
    );
    expect(
      arabic.contains(
        '\u0647\u064e\u0630\u064e\u0627 \u0627\u0644\u0652\u064a\u064e\u0648\u0652\u0645\u0650',
      ),
      isFalse,
    );
  });

  test('blessings_acknowledgment cautious source and wording', () async {
    final morningRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/morning_blessings_acknowledgment.json',
    );
    final eveningRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/evening_blessings_acknowledgment.json',
    );
    final morning = DuaItemContent.fromJson(
      jsonDecode(morningRaw) as Map<String, dynamic>,
    );
    final evening = DuaItemContent.fromJson(
      jsonDecode(eveningRaw) as Map<String, dynamic>,
    );
    expect(
      morning.entries.single.arabic.contains(
        '\u0645\u064e\u0627 \u0623\u064e\u0635\u0652\u0628\u064e\u062d\u064e \u0628\u0650\u064a',
      ),
      isTrue,
    );
    expect(
      evening.entries.single.arabic.contains(
        '\u0645\u064e\u0627 \u0623\u064e\u0645\u0652\u0633\u064e\u0649 \u0628\u0650\u064a',
      ),
      isTrue,
    );
    expect(
      morning.entries.single.arabic.contains(
        '\u0623\u064e\u0648\u0652 \u0628\u0650\u0623\u064e\u062d\u064e\u062f\u064d \u0645\u0650\u0646\u0652 \u062e\u064e\u0644\u0652\u0642\u0650\u0643\u064e',
      ),
      isTrue,
    );
    expect(
      evening.entries.single.arabic.contains(
        '\u0623\u064e\u0648\u0652 \u0628\u0650\u0623\u064e\u062d\u064e\u062f\u064d \u0645\u0650\u0646\u0652 \u062e\u064e\u0644\u0652\u0642\u0650\u0643\u064e',
      ),
      isTrue,
    );
    expect(morning.source.contains('861'), isTrue);
    expect(
      morning.source.contains(
        '\u0418\u0431\u043d \u0425\u0438\u0431\u0431\u0430\u043d',
      ),
      isTrue,
    );
    expect(evening.source.contains('861'), isTrue);
    expect(
      evening.source.contains(
        '\u0418\u0431\u043d \u0425\u0438\u0431\u0431\u0430\u043d',
      ),
      isTrue,
    );
  });

  test('three surahs order repeat and evening notes', () async {
    final morningRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/morning_three_surahs.json',
    );
    final eveningRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/evening_three_surahs.json',
    );
    final morning = DuaItemContent.fromJson(
      jsonDecode(morningRaw) as Map<String, dynamic>,
    );
    final evening = DuaItemContent.fromJson(
      jsonDecode(eveningRaw) as Map<String, dynamic>,
    );
    expect(morning.entries.length, 3);
    expect(evening.entries.length, 3);
    for (var i = 0; i < 3; i++) {
      expect(morning.entries[i].arabic, evening.entries[i].arabic);
      expect(morning.entries[i].repeat, 3);
      expect(evening.entries[i].repeat, 3);
    }
    expect(
      morning.entries[0].arabic.contains(
        '\u0623\u064e\u062d\u064e\u062f\u064c',
      ),
      isTrue,
    );
    expect(
      morning.entries[1].arabic.contains(
        '\u0627\u0644\u0652\u0641\u064e\u0644\u064e\u0642\u0650',
      ),
      isTrue,
    );
    expect(
      morning.entries[2].arabic.contains(
        '\u0627\u0644\u0646\u0651\u064e\u0627\u0633\u0650',
      ),
      isTrue,
    );
    expect(
      morning.entries[0].notes!.contains('\u0423\u0442\u0440\u043e\u043c'),
      isTrue,
    );
    expect(
      evening.entries[0].notes!.contains(
        '\u0412\u0435\u0447\u0435\u0440\u043e\u043c',
      ),
      isTrue,
    );
  });

  test('morning_creation_praise repeat and full text', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/morning_creation_praise.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(item.repeat, 3);
    expect(
      arabic.contains(
        '\u0648\u064e\u0628\u0650\u062d\u064e\u0645\u0652\u062f\u0650\u0647\u0650',
      ),
      isTrue,
    );
    expect(
      arabic.contains(
        '\u0639\u064e\u062f\u064e\u062f\u064e \u062e\u064e\u0644\u0652\u0642\u0650\u0647\u0650',
      ),
      isTrue,
    );
    expect(
      arabic.contains(
        '\u0648\u064e\u0631\u0650\u0636\u064e\u0627 \u0646\u064e\u0641\u0652\u0633\u0650\u0647\u0650',
      ),
      isTrue,
    );
    expect(
      arabic.contains(
        '\u0648\u064e\u0632\u0650\u0646\u064e\u0629\u064e \u0639\u064e\u0631\u0652\u0634\u0650\u0647\u0650',
      ),
      isTrue,
    );
    expect(
      arabic.contains(
        '\u0648\u064e\u0645\u0650\u062f\u064e\u0627\u062f\u064e \u0643\u064e\u0644\u0650\u0645\u064e\u0627\u062a\u0650\u0647\u0650',
      ),
      isTrue,
    );
    expect(
      arabic.indexOf(
        '\u0639\u064e\u062f\u064e\u062f\u064e \u062e\u064e\u0644\u0652\u0642\u0650\u0647\u0650',
      ),
      lessThan(
        arabic.indexOf(
          '\u0648\u064e\u0631\u0650\u0636\u064e\u0627 \u0646\u064e\u0641\u0652\u0633\u0650\u0647\u0650',
        ),
      ),
    );
    expect(
      arabic.indexOf(
        '\u0648\u064e\u0631\u0650\u0636\u064e\u0627 \u0646\u064e\u0641\u0652\u0633\u0650\u0647\u0650',
      ),
      lessThan(
        arabic.indexOf(
          '\u0648\u064e\u0632\u0650\u0646\u064e\u0629\u064e \u0639\u064e\u0631\u0652\u0634\u0650\u0647\u0650',
        ),
      ),
    );
  });

  test('evening_creation_protection distinct from stopping_place', () async {
    final eveningRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/evening_creation_protection.json',
    );
    final stoppingRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/stopping_place.json',
    );
    final evening = DuaItemContent.fromJson(
      jsonDecode(eveningRaw) as Map<String, dynamic>,
    );
    final stopping = DuaItemContent.fromJson(
      jsonDecode(stoppingRaw) as Map<String, dynamic>,
    );
    expect(evening.entries.single.arabic, stopping.entries.single.arabic);
    expect(evening.repeat, 3);
    expect(stopping.repeat, 1);
    expect(evening.id, isNot(stopping.id));
    expect(
      evening.notes!.contains('\u0442\u0440\u0438 \u0440\u0430\u0437\u0430'),
      isTrue,
    );
  });

  test('pack010 catalog placement in morning_evening', () async {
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

    for (final id in pack010Ids) {
      expect(sectionFor(id), 'morning_evening');
    }

    final section = catalog.sections.firstWhere(
      (s) => s.id == 'morning_evening',
    );
    final ids = section.items.map((e) => e.id).toList();

    for (final id in morningIds) {
      expect(ids.contains(id), isTrue);
    }
    for (final id in eveningIds) {
      expect(ids.contains(id), isTrue);
    }

    expect(
      ids.indexOf('morning_by_your_power'),
      greaterThan(ids.indexOf('morning_beneficial_knowledge')),
    );
    expect(
      ids.indexOf('evening_by_your_power'),
      greaterThan(ids.indexOf('morning_adhkar')),
    );

    expect(
      catalog.titleFor('morning_by_your_power'),
      '\u0423\u0442\u0440\u043e \u043d\u0430\u0441\u0442\u0443\u043f\u0438\u043b\u043e \u043f\u043e \u0432\u043e\u043b\u0435 \u0410\u043b\u043b\u0430\u0445\u0430',
    );
    expect(
      catalog.titleFor('evening_creation_protection'),
      '\u0412\u0435\u0447\u0435\u0440\u043d\u044f\u044f \u0437\u0430\u0449\u0438\u0442\u0430 \u0441\u043e\u0432\u0435\u0440\u0448\u0435\u043d\u043d\u044b\u043c\u0438 \u0441\u043b\u043e\u0432\u0430\u043c\u0438 \u0410\u043b\u043b\u0430\u0445\u0430',
    );
  });

  test('pack009 sample unchanged', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/fear_of_shirk.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(
      item.entries.single.arabic.contains(
        '\u0648\u064e\u0623\u064e\u0646\u064e\u0627 \u0623\u064e\u0639\u0652\u0644\u064e\u0645\u064f',
      ),
      isTrue,
    );
  });

  test('morning_by_allah uses the matching Abu Dawud wording', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/morning_by_allah.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(
      item.entries.single.arabic.contains(
        '\u0648\u064e\u0625\u0650\u0644\u064e\u064a\u0652\u0643\u064e \u0627\u0644\u0646\u0651\u064f\u0634\u064f\u0648\u0631\u064f',
      ),
      isTrue,
    );
    expect(item.source.contains('5068'), isTrue);
  });
}
