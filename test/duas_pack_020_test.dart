import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/data/duas_content_service.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack020Ids) {
      test('pack020 loads $id for $locale', () async {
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

  test('pack020 types and references', () async {
    Future<DuaItemContent> load(String id) async {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      return DuaItemContent.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }

    expect((await load('after_waking_adhkar')).kind, DuaItemKind.collection);
    expect((await load('before_travel')).kind, DuaItemKind.collection);
    expect((await load('after_sleep_dua')).kind, DuaItemKind.reference);
    expect((await load('gratitude_new_life')).kind, DuaItemKind.reference);
    expect((await load('before_wudu')).kind, DuaItemKind.physical);
    expect((await load('returning_home')).kind, DuaItemKind.reference);
    expect((await load('new_home')).kind, DuaItemKind.reference);

    expect((await load('after_sleep_dua')).relatedDuaId, 'waking_up');
    expect((await load('gratitude_new_life')).relatedDuaId, 'waking_up');
    expect((await load('before_wudu')).entries.single.arabic, 'بِسْمِ اللَّهِ');
    expect((await load('returning_home')).relatedDuaId, 'return_from_travel');
    expect((await load('new_home')).relatedDuaId, 'stopping_place');
  });

  test('pack020 collections have no shared arabic or repeat', () async {
    for (final id in ['after_waking_adhkar', 'before_travel']) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      expect(decoded.containsKey('arabic'), isFalse, reason: id);
      expect(decoded.containsKey('repeat'), isFalse, reason: id);
      expect(decoded['entries'], isNull, reason: id);
    }
  });

  test('after_waking_adhkar does not duplicate same dua twice', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_waking_adhkar.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.itemIds.contains('after_sleep_dua'), isTrue);
    expect(item.itemIds.contains('waking_up'), isFalse);
    expect(item.itemIds.contains('gratitude_new_life'), isFalse);
    expect(item.itemIds.length, item.itemIds.toSet().length);
  });

  test('before_travel excludes stopping_place and returning_home', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/before_travel.json',
    );
    final ids = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    ).itemIds;
    expect(ids, ['leaving_home', 'travel_dua']);
    expect(ids.contains('stopping_place'), isFalse);
    expect(ids.contains('returning_home'), isFalse);
  });

  test('pack020 repeat values for physical cards', () async {
    for (final id in [
      'waking_at_night_dua',
      'going_to_prayer',
      'traveler_dua',
    ]) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      final item = DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      expect(item.repeat, 1, reason: id);
    }
    final beforeWudu = DuaItemContent.fromJson(
      jsonDecode(
        await rootBundle.loadString('assets/content/ru/duas/items/before_wudu.json'),
      ) as Map<String, dynamic>,
    );
    expect(beforeWudu.repeat, 1);
  });

  test('waking_at_night_dua full approved text', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/waking_at_night_dua.json',
    );
    final arabic = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    ).entries.single.arabic;
    expect(arabic.contains('لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ'), isTrue);
    expect(arabic.contains('وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ'), isTrue);
    expect(arabic.contains('اللَّهُمَّ اغْفِرْ لِي'), isTrue);
  });

  test('after_sleep resolves to waking_up without duplicate file', () async {
    var duplicate = false;
    try {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/after_sleep_dua.json',
      );
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      duplicate = decoded.containsKey('entries') && decoded['entries'] != null;
    } catch (_) {}
    expect(duplicate, isFalse);

    final service = DuasContentService(locale: const Locale('ru'));
    final resolved = await service.resolveItem('after_sleep_dua');
    final waking = await service.loadItem('waking_up');
    expect(resolved!.entries.single.arabic, waking!.entries.single.arabic);
    expect(resolved.entries.single.arabic.contains('أَحْيَانَا'), isTrue);
    expect(resolved.entries.single.arabic.contains('أَمَاتَنَا'), isTrue);
    expect(resolved.entries.single.arabic.contains('النُّشُورُ'), isTrue);
  });

  test('traveler_dua is distinct from travel_dua', () async {
    final travelerRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/traveler_dua.json',
    );
    final travelRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/travel_dua.json',
    );
    final traveler = DuaItemContent.fromJson(
      jsonDecode(travelerRaw) as Map<String, dynamic>,
    );
    final travel = DuaItemContent.fromJson(
      jsonDecode(travelRaw) as Map<String, dynamic>,
    );
    expect(traveler.entries.single.arabic.contains('فِي سَفَرِي هَذَا'), isTrue);
    expect(traveler.entries.single.arabic.contains('إِنِّي أَسْأَلُكَ'), isTrue);
    expect(travel.entries.single.arabic.contains('إِنَّا نَسْأَلُكَ'), isTrue);
    expect(traveler.entries.single.arabic, isNot(travel.entries.single.arabic));
  });

  test('going_to_prayer approved boundary only', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/going_to_prayer.json',
    );
    final arabic = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    ).entries.single.arabic;
    expect(arabic.contains('فِي قَلْبِي نُورًا'), isTrue);
    expect(arabic.contains('فِي لِسَانِي نُورًا'), isTrue);
    expect(arabic.contains('مِنْ خَلْفِي نُورًا'), isTrue);
    expect(arabic.contains('مِنْ أَمَامِي نُورًا'), isTrue);
    expect(arabic.contains('مِنْ فَوْقِي نُورًا'), isTrue);
    expect(arabic.contains('مِنْ تَحْتِي نُورًا'), isTrue);
    expect(arabic.contains('اللَّهُمَّ أَعْطِنِي نُورًا'), isTrue);
    expect(arabic.contains('وَعَنْ يَمِينِي نُورًا'), isFalse);
  });

  test('reference targets resolve without cycles', () async {
    final service = DuasContentService(locale: const Locale('ru'));
    for (final id in [
      'after_sleep_dua',
      'gratitude_new_life',
      'returning_home',
      'new_home',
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

    for (final collectionId in ['after_waking_adhkar', 'before_travel']) {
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

  test('pack020 catalog placement and localized titles ru', () async {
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

    expect(sectionFor('waking_at_night_dua'), 'before_sleep');
    expect(sectionFor('after_sleep_dua'), 'after_waking');
    expect(sectionFor('gratitude_new_life'), 'after_waking');
    expect(sectionFor('after_waking_adhkar'), 'after_waking');
    expect(sectionFor('before_wudu'), 'prayer_mosque');
    expect(sectionFor('going_to_prayer'), 'prayer_mosque');
    expect(sectionFor('before_travel'), 'home_travel');
    expect(sectionFor('traveler_dua'), 'home_travel');
    expect(sectionFor('returning_home'), 'home_travel');
    expect(sectionFor('new_home'), 'home_travel');

    expect(
      catalog.titleFor('before_wudu'),
      'Перед омовением',
    );
    expect(
      catalog.titleFor('new_home'),
      'При заселении в новое место',
    );
  });

  test('pack020 localized titles all locales', () async {
    const expected = {
      'tg': {
        'traveler_dua': 'Дуои мусофир',
        'before_wudu': 'Пеш аз таҳорат',
      },
      'uz': {
        'traveler_dua': 'Musofirning duosi',
        'before_wudu': 'Tahoratdan oldin',
      },
      'en': {
        'traveler_dua': 'Supplication of the traveller',
        'before_wudu': 'Before wudu',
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

  test('existing cards unchanged samples', () async {
    final wakingUpRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/waking_up.json',
    );
    final wakingUp = DuaItemContent.fromJson(
      jsonDecode(wakingUpRaw) as Map<String, dynamic>,
    );
    expect(wakingUp.entries.single.arabic.contains('أَحْيَانَا'), isTrue);
    expect(wakingUp.source.contains('6324'), isTrue);

    final travelRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/travel_dua.json',
    );
    final travel = DuaItemContent.fromJson(
      jsonDecode(travelRaw) as Map<String, dynamic>,
    );
    expect(travel.entries.single.arabic.contains('سُبْحَانَ'), isTrue);

    final stoppingRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/stopping_place.json',
    );
    final stopping = DuaItemContent.fromJson(
      jsonDecode(stoppingRaw) as Map<String, dynamic>,
    );
    expect(
      stopping.entries.single.arabic.contains('بِكَلِمَاتِ اللَّهِ التَّامَّاتِ'),
      isTrue,
    );
  });
}
