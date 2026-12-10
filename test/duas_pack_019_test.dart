import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/data/duas_content_service.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  const wrongPackIds = [
    'distress_tawhid_three_names',
    'yunus_distress',
    'sufficient_allah_and_trust',
    'entrust_affair_to_allah',
    'after_unwanted_event_decree',
    'fear_of_people_allah_sufficient',
    'protection_from_enemy',
    'allah_suffice_against_them',
    'fear_and_grief_reliance',
  ];

  const morningEveningCatalogIds = [
    'morning_adhkar',
    'evening_adhkar',
    'ayat_al_kursi',
    'three_quls',
    'last_two_ayahs_baqarah',
    'daily_essential_duas',
  ];

  test('wrong pack019 IDs are not integrated', () async {
    for (final id in wrongPackIds) {
      var exists = false;
      try {
        await rootBundle.loadString('assets/content/ru/duas/items/$id.json');
        exists = true;
      } catch (_) {}
      expect(exists, isFalse, reason: id);
    }
  });

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack019Ids) {
      test('pack019 loads $id for $locale', () async {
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

  test('pack019 collection types', () async {
    Future<DuaItemContent> load(String id) async {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      return DuaItemContent.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }

    expect((await load('morning_adhkar')).kind, DuaItemKind.collection);
    expect((await load('evening_adhkar')).kind, DuaItemKind.collection);
    expect((await load('daily_essential_duas')).kind, DuaItemKind.collection);
    expect(
      (await load('other_after_prayer_adhkar')).kind,
      DuaItemKind.collection,
    );
    expect((await load('ayat_al_kursi')).kind, DuaItemKind.reference);
    expect((await load('sleep_ayat_al_kursi')).kind, DuaItemKind.reference);
    expect(
      (await load('sleep_last_ayahs_baqarah')).kind,
      DuaItemKind.reference,
    );
    expect(
      (await load('sleep_three_quls')).kind,
      DuaItemKind.collectionReference,
    );
  });

  test('pack019 collections have no arabic or repeat', () async {
    for (final id in [
      'morning_adhkar',
      'evening_adhkar',
      'daily_essential_duas',
      'other_after_prayer_adhkar',
      'three_quls',
    ]) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      expect(decoded.containsKey('arabic'), isFalse, reason: id);
      expect(decoded.containsKey('repeat'), isFalse, reason: id);
      expect(decoded['entries'], isNull, reason: id);
    }
  });

  test('pack019 reference links resolve to existing physical cards', () async {
    final service = DuasContentService(locale: const Locale('ru'));

    final ayat = await service.loadItem('ayat_al_kursi');
    expect(ayat!.relatedDuaId, 'ayat_al_kursi_after_prayer');
    expect(await service.loadItem(ayat.relatedDuaId!), isNotNull);

    final sleepAyat = await service.loadItem('sleep_ayat_al_kursi');
    expect(sleepAyat!.relatedDuaId, 'ayat_al_kursi_after_prayer');
    expect(sleepAyat.repeat, 1);

    final sleepBaqarah = await service.loadItem('sleep_last_ayahs_baqarah');
    expect(sleepBaqarah!.relatedDuaId, 'last_two_ayahs_baqarah');
    expect(await service.loadItem(sleepBaqarah.relatedDuaId!), isNotNull);
  });

  test('sleep references share physical ayat al-kursi and baqarah ids', () async {
    final ayat = await rootBundle.loadString(
      'assets/content/ru/duas/items/ayat_al_kursi.json',
    );
    final sleepAyat = await rootBundle.loadString(
      'assets/content/ru/duas/items/sleep_ayat_al_kursi.json',
    );
    final ayatItem = DuaItemContent.fromJson(
      jsonDecode(ayat) as Map<String, dynamic>,
    );
    final sleepItem = DuaItemContent.fromJson(
      jsonDecode(sleepAyat) as Map<String, dynamic>,
    );
    expect(ayatItem.relatedDuaId, sleepItem.relatedDuaId);

    final baqarah = DuaItemContent.fromJson(
      jsonDecode(
        await rootBundle.loadString(
          'assets/content/ru/duas/items/last_two_ayahs_baqarah.json',
        ),
      ) as Map<String, dynamic>,
    );
    final sleepBaqarah = DuaItemContent.fromJson(
      jsonDecode(
        await rootBundle.loadString(
          'assets/content/ru/duas/items/sleep_last_ayahs_baqarah.json',
        ),
      ) as Map<String, dynamic>,
    );
    expect(sleepBaqarah.relatedDuaId, baqarah.id);
  });

  test('three_quls contains exactly three surah entries', () async {
    final service = DuasContentService(locale: const Locale('ru'));
    final threeQuls = (await service.loadItem('three_quls'))!;
    final count = await service.countPrayerEntriesForCollection(threeQuls);
    expect(count, 3);

    final morningRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/morning_three_surahs.json',
    );
    final morning = DuaItemContent.fromJson(
      jsonDecode(morningRaw) as Map<String, dynamic>,
    );
    expect(morning.entries[0].arabic.contains('قُلْ هُوَ اللَّهُ أَحَدٌ'), isTrue);
    expect(
      morning.entries[1].arabic.contains('قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ'),
      isTrue,
    );
    expect(
      morning.entries[2].arabic.contains('قُلْ أَعُوذُ بِرَبِّ النَّاسِ'),
      isTrue,
    );
  });

  test('sleep_three_quls uses sequence_repeat not total 9', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/sleep_three_quls.json',
    );
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final item = DuaItemContent.fromJson(decoded);
    expect(item.sequenceRepeat, 3);
    expect(decoded['repeat'], isNull);
    expect(item.relatedCollectionId, 'three_quls');
  });

  test('last_two_ayahs_baqarah full text boundaries', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/last_two_ayahs_baqarah.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('آمَنَ الرَّسُولُ بِمَا أُنْزِلَ إِلَيْهِ'), isTrue);
    expect(
      arabic.contains('فَانْصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ'),
      isTrue,
    );
    expect(arabic.contains('رَبَّنَا لَا تُؤَاخِذْنَا'), isTrue);
  });

  test('morning and evening collections only use existing ids', () async {
    final itemsDir = Directory('assets/content/ru/duas/items');
    final existing = itemsDir
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last.replaceAll('.json', ''))
        .toSet();

    Future<List<String>> ids(String collectionId) async {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$collectionId.json',
      );
      return DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      ).itemIds;
    }

    for (final id in await ids('morning_adhkar')) {
      expect(existing.contains(id), isTrue, reason: id);
    }
    for (final id in await ids('evening_adhkar')) {
      expect(existing.contains(id), isTrue, reason: id);
      expect(id.startsWith('morning_') && id != 'morning_evening_afiyah', isFalse, reason: id);
    }
  });

  test('other_after_prayer_adhkar excludes ruku and tashahhud cross-links', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/other_after_prayer_adhkar.json',
    );
    final ids = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    ).itemIds;
    expect(ids.contains('four_trials_after_tashahhud'), isFalse);
    expect(ids.contains('ruku_sujud_forgiveness'), isFalse);
    expect(ids.contains('ruku_sujud_holy_lord'), isFalse);
    expect(ids.contains('ayat_al_kursi_after_prayer'), isFalse);
    expect(ids.contains('help_in_worship'), isTrue);
  });

  test('pack019 catalog placement ru', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/catalog.json',
    );
    final catalog = DuasCatalog.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );

    List<String> sectionIdsFor(String itemId) {
      return catalog.sections
          .where((s) => s.items.any((item) => item.id == itemId))
          .map((s) => s.id)
          .toList();
    }

    final morningEvening = catalog.sections.firstWhere(
      (s) => s.id == 'morning_evening',
    );
    for (final id in morningEveningCatalogIds) {
      expect(morningEvening.items.any((item) => item.id == id), isTrue);
    }

    expect(sectionIdsFor('other_after_prayer_adhkar'), ['after_prayer']);
    expect(
      sectionIdsFor('sleep_ayat_al_kursi'),
      ['before_sleep'],
    );
    expect(sectionIdsFor('sleep_three_quls'), ['before_sleep']);
    expect(sectionIdsFor('sleep_last_ayahs_baqarah'), ['before_sleep']);

    final trials = catalog.sections.firstWhere((s) => s.id == 'trials');
    expect(trials.disclaimer, isNull);
    for (final id in wrongPackIds) {
      expect(trials.items.any((item) => item.id == id), isFalse);
    }

    final protection = catalog.sections.firstWhere((s) => s.id == 'protection');
    expect(protection.disclaimer, isNull);
    for (final id in wrongPackIds) {
      expect(protection.items.any((item) => item.id == id), isFalse);
    }
  });

  test('pack019 localized sleep titles', () async {
    final expected = {
      'ru': {
        'sleep_ayat_al_kursi': 'Аят аль-Курси перед сном',
        'sleep_three_quls': 'Три последние суры перед сном',
        'sleep_last_ayahs_baqarah': 'Последние аяты «Аль-Бакара» перед сном',
      },
      'tg': {
        'sleep_ayat_al_kursi': 'Оятулкурсӣ пеш аз хоб',
        'sleep_three_quls': 'Се сураи охир пеш аз хоб',
        'sleep_last_ayahs_baqarah': 'Оятҳои охири «Бақара» пеш аз хоб',
      },
      'uz': {
        'sleep_ayat_al_kursi': 'Uyqudan oldin Oyatul Kursiy',
        'sleep_three_quls': 'Uyqudan oldin oxirgi uch sura',
        'sleep_last_ayahs_baqarah':
            'Uyqudan oldin «Baqara» surasining oxirgi oyatlari',
      },
      'en': {
        'sleep_ayat_al_kursi': 'Ayat al-Kursi before sleep',
        'sleep_three_quls': 'The final three surahs before sleep',
        'sleep_last_ayahs_baqarah':
            'The final verses of al-Baqarah before sleep',
      },
    };

    for (final locale in expected.keys) {
      final raw = await rootBundle.loadString(
        'assets/content/$locale/duas/catalog.json',
      );
      final catalog = DuasCatalog.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      for (final entry in expected[locale]!.entries) {
        expect(catalog.titleFor(entry.key), entry.value);
      }
    }
  });

  test('ayat_al_kursi_after_prayer unchanged', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/ayat_al_kursi_after_prayer.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.id, 'ayat_al_kursi_after_prayer');
    expect(item.entries.single.arabic.contains('الْحَيُّ الْقَيُّومُ'), isTrue);
    expect(item.repeat, 1);
  });

  test('morning_three_surahs unchanged', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/morning_three_surahs.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.length, 3);
    expect(item.entries.every((e) => e.repeat == 3), isTrue);
  });

  test('sleep context notes and sources stored separately', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/sleep_ayat_al_kursi.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.notes!.contains('Абу Хурайры'), isTrue);
    expect(item.contextSource!.contains('аль-Бухари'), isTrue);
    expect(item.source, isEmpty);
  });
}
