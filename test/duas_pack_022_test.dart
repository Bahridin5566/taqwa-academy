import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/data/duas_content_service.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  const referenceIds = [
    'ease_in_affairs',
    'distress',
    'misfortune',
    'during_rain',
  ];

  const collectionIds = [
    'anxiety',
    'grief',
    'fear',
    'illness',
    'poverty',
    'debts',
  ];

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack022Ids) {
      test('pack022 loads $id for $locale', () async {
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

  test('pack022 types and references', () async {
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

    expect((await load('ease_in_affairs')).relatedDuaId, 'make_difficulty_easy');
    expect((await load('distress')).relatedDuaId, 'distress_dua');
    expect((await load('misfortune')).relatedDuaId, 'calamity_dua');
    expect((await load('during_rain')).relatedDuaId, 'when_raining');
  });

  test('pack022 collections have no shared arabic or repeat', () async {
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

  test('ease_in_affairs resolves to make_difficulty_easy without duplicate', () async {
    final wrapperRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/ease_in_affairs.json',
    );
    final wrapper = DuaItemContent.fromJson(
      jsonDecode(wrapperRaw) as Map<String, dynamic>,
    );
    expect(wrapper.entries, isEmpty);

    final service = DuasContentService(locale: const Locale('ru'));
    final resolved = await service.resolveItem('ease_in_affairs');
    final source = await service.loadItem('make_difficulty_easy');
    expect(resolved!.entries.single.arabic, source!.entries.single.arabic);
    expect(
      resolved.entries.single.arabic.contains('اللَّهُمَّ لَا سَهْلَ'),
      isTrue,
    );
  });

  test('anxiety collection composition and mental health note', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/anxiety.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.itemIds, ['anxiety_and_debt', 'distress_dua', 'yunus_dua']);
    expect(item.notes!.contains('психическому здоровью'), isTrue);
    expect(item.itemIds.contains('calamity_dua'), isFalse);
  });

  test('grief collection preserves natural sorrow note', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/grief.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.itemIds, ['anxiety_and_debt', 'calamity_dua', 'yunus_dua']);
    expect(item.notes!.contains('естественную печаль'), isTrue);
    expect(item.notes!.contains('самоповреждении'), isTrue);
  });

  test('fear collection safety note and no revenge formulas', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/fear.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(
      item.itemIds,
      [
        'bismillah_protection',
        'seeking_refuge_from_self',
        'debt_enemy_rejoicing',
        'severe_trials_bad_fate',
      ],
    );
    expect(item.notes!.contains('экстренные службы'), isTrue);
    expect(item.notes!.contains('безопасное место'), isTrue);
  });

  test('illness collection reuses illness_healing cards only', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/illness.json',
    );
    final ids = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    ).itemIds;
    expect(ids, [
      'healing_lord_of_mankind',
      'healing_sick',
      'fever_cooling_supplication',
      'pain_in_body',
      'ayyub_affliction_mercy',
    ]);
    expect(ids.contains('calamity_dua'), isFalse);

    final notes = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    ).notes!;
    expect(notes.contains('медицинскую помощь'), isTrue);
  });

  test('distress resolves to distress_dua not yunus merge', () async {
    final service = DuasContentService(locale: const Locale('ru'));
    final resolved = await service.resolveItem('distress');
    final distressDua = await service.loadItem('distress_dua');
    expect(resolved!.entries.single.arabic, distressDua!.entries.single.arabic);
    expect(resolved.entries.single.arabic.contains('فَاغْفِرْ لِي'), isFalse);
    expect(resolved.notes!.contains('профессиональная помощь'), isTrue);
  });

  test('poverty collection includes halal sufficiency fragment', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/poverty.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.itemIds, [
      'lawful_sufficiency_and_grace',
      'need_for_allah_goodness',
      'after_prayer_refuge_disbelief_poverty_grave',
    ]);
    expect(item.notes!.contains('закят'), isTrue);
    expect(item.notes!.contains('быстрое богатство'), isFalse);
  });

  test('debts collection and repayment duty note', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/debts.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.itemIds, [
      'anxiety_and_debt',
      'debt_enemy_rejoicing',
      'before_salam_sin_and_debt',
      'lawful_sufficiency_and_grace',
    ]);
    expect(item.notes!.contains('возвращать долги'), isTrue);
  });

  test('misfortune resolves to full calamity_dua text', () async {
    final service = DuasContentService(locale: const Locale('ru'));
    final resolved = await service.resolveItem('misfortune');
    expect(resolved!.entries.single.arabic.contains('إِنَّا لِلَّهِ'), isTrue);
    expect(resolved.entries.single.arabic.contains('أَخْلِفْ لِي خَيْرًا'), isTrue);
  });

  test('during_rain resolves to when_raining not after_rain', () async {
    final service = DuasContentService(locale: const Locale('ru'));
    final resolved = await service.resolveItem('during_rain');
    final whenRaining = await service.loadItem('when_raining');
    final afterRain = await service.loadItem('after_rain');
    expect(resolved!.entries.single.arabic, whenRaining!.entries.single.arabic);
    expect(resolved.entries.single.arabic, 'اللَّهُمَّ صَيِّبًا نَافِعًا');
    expect(resolved.entries.single.arabic, isNot(afterRain!.entries.single.arabic));
  });

  test('anxiety and grief do not duplicate anxiety_and_debt file', () async {
    final anxietyRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/anxiety.json',
    );
    final griefRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/grief.json',
    );
    expect(
      DuaItemContent.fromJson(jsonDecode(anxietyRaw) as Map<String, dynamic>).kind,
      DuaItemKind.collection,
    );
    expect(
      DuaItemContent.fromJson(jsonDecode(griefRaw) as Map<String, dynamic>).kind,
      DuaItemKind.collection,
    );
    expect(
      File('assets/content/ru/duas/items/anxiety_and_debt.json').existsSync(),
      isTrue,
    );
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

  test('pack022 catalog placement ru', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/catalog.json',
    );
    final catalog = DuasCatalog.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );

    expect(sectionFor(catalog, 'ease_in_affairs'), 'work_study');
    for (final id in [
      'anxiety',
      'grief',
      'fear',
      'illness',
      'distress',
      'poverty',
      'debts',
      'misfortune',
    ]) {
      expect(sectionFor(catalog, id), 'trials');
    }
    expect(sectionFor(catalog, 'during_rain'), 'nature');

    expect(catalog.titleFor('poverty'), 'При бедности и нужде');
    expect(catalog.titleFor('distress'), 'При сильном переживании');
  });

  test('pack022 localized titles all locales', () async {
    const expected = {
      'tg': {
        'ease_in_affairs': 'Дархости осонӣ дар корҳо',
        'during_rain': 'Ҳангоми борон',
      },
      'uz': {
        'ease_in_affairs': 'Ishlarni yengillashtirishni so‘rash',
        'during_rain': 'Yomg‘ir paytida',
      },
      'en': {
        'ease_in_affairs': 'Asking for ease in one’s affairs',
        'during_rain': 'During rain',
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
    final makeEasyRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/make_difficulty_easy.json',
    );
    final distressRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/distress_dua.json',
    );
    final calamityRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/calamity_dua.json',
    );
    final rainRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/when_raining.json',
    );

    expect(
      DuaItemContent.fromJson(jsonDecode(makeEasyRaw) as Map<String, dynamic>)
          .entries
          .single
          .arabic
          .contains('لَا سَهْلَ'),
      isTrue,
    );
    expect(
      DuaItemContent.fromJson(jsonDecode(distressRaw) as Map<String, dynamic>)
          .entries
          .single
          .arabic
          .contains('لَا إِلَهَ إِلَّا اللَّهُ الْعَظِيمُ'),
      isTrue,
    );
    expect(
      DuaItemContent.fromJson(jsonDecode(calamityRaw) as Map<String, dynamic>)
          .entries
          .single
          .arabic
          .contains('إِنَّا لِلَّهِ'),
      isTrue,
    );
    expect(
      DuaItemContent.fromJson(jsonDecode(rainRaw) as Map<String, dynamic>)
          .entries
          .single
          .arabic,
      'اللَّهُمَّ صَيِّبًا نَافِعًا',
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
