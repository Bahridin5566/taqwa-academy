import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pack008Ids = [
    'help_in_worship',
    'guidance_piety_chastity',
    'refuge_from_useless_knowledge',
    'purification_of_soul',
    'steadfast_heart',
    'ask_for_allahs_love',
    'ask_for_paradise',
    'forgiveness_in_prayer',
    'religion_world_hereafter',
    'good_ending',
  ];

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack008Ids) {
      test('pack008 loads $id for $locale', () async {
        final raw = await rootBundle.loadString(
          'assets/content/$locale/duas/items/$id.json',
        );
        final item = DuaItemContent.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
        expect(item.id, id);
        expect(item.isAvailable, isTrue);
        expect(item.entries.single.arabic, isNotEmpty);
        expect(item.source, isNotEmpty);
        expect(item.notes, isNotEmpty);
      });
    }
  }

  test('help_in_worship full text and repeat', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/help_in_worship.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic.contains('وَحُسْنِ عِبَادَتِكَ'), isTrue);
    expect(item.repeat, 1);
    expect(item.notes!.contains('перед салямом'), isTrue);
    expect(item.notes!.contains('после завершения намаза'), isTrue);
  });

  test('guidance_piety_chastity four qualities in order', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/guidance_piety_chastity.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('الْهُدَى'), isTrue);
    expect(arabic.contains('التُّقَى'), isTrue);
    expect(arabic.contains('الْعَفَافَ'), isTrue);
    expect(arabic.contains('الْغِنَى'), isTrue);
    expect(item.repeat, isNull);
  });

  test('refuge_from_useless_knowledge full text', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/refuge_from_useless_knowledge.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('لَا يُسْتَجَابُ لَهَا'), isTrue);
    expect(arabic.contains('لَا يُسْمَعُ'), isFalse);
    expect(arabic.contains('لَا يَخْشَعُ'), isTrue);
  });

  test('purification_of_soul distinct from refuge card', () async {
    final soulRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/purification_of_soul.json',
    );
    final refugeRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/refuge_from_useless_knowledge.json',
    );
    final soul = DuaItemContent.fromJson(
      jsonDecode(soulRaw) as Map<String, dynamic>,
    );
    final refuge = DuaItemContent.fromJson(
      jsonDecode(refugeRaw) as Map<String, dynamic>,
    );
    expect(soul.entries.single.arabic.contains('أَنْتَ خَيْرُ مَنْ زَكَّاهَا'), isTrue);
    expect(soul.entries.single.arabic, isNot(refuge.entries.single.arabic));
  });

  test('steadfast_heart singular qalbi', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/steadfast_heart.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic.contains('ثَبِّتْ قَلْبِي'), isTrue);
    expect(item.entries.single.arabic.contains('يَا مُقَلِّبَ الْقُلُوبِ'), isTrue);
  });

  test('ask_for_allahs_love full text and source', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/ask_for_allahs_love.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('الْمَاءِ الْبَارِدِ'), isTrue);
    expect(arabic.contains('اللَّهُمَّ اجْعَلْ'), isTrue);
    expect(item.source.contains('Дауда'), isTrue);
    expect(item.notes!.contains('Дауда'), isTrue);
  });

  test('ask_for_paradise concise formula', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/ask_for_paradise.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('الْجَنَّةَ'), isTrue);
    expect(arabic.contains('مِنَ النَّارِ'), isTrue);
    expect(item.repeat, isNull);
  });

  test('forgiveness_in_prayer distinct from sayyidul_istighfar', () async {
    final prayerRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/forgiveness_in_prayer.json',
    );
    final sayyidRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/sayyidul_istighfar.json',
    );
    final prayer = DuaItemContent.fromJson(
      jsonDecode(prayerRaw) as Map<String, dynamic>,
    );
    final sayyid = DuaItemContent.fromJson(
      jsonDecode(sayyidRaw) as Map<String, dynamic>,
    );
    expect(prayer.entries.single.arabic.contains('ظُلْمًا كَثِيرًا'), isTrue);
    expect(prayer.entries.single.arabic.contains('مَغْفِرَةً مِنْ عِنْدِكَ'), isTrue);
    expect(prayer.entries.single.arabic, isNot(sayyid.entries.single.arabic));
  });

  test('religion_world_hereafter five parts', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/religion_world_hereafter.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('دِينِيَ'), isTrue);
    expect(arabic.contains('دُنْيَايَ'), isTrue);
    expect(arabic.contains('آخِرَتِيَ'), isTrue);
    expect(arabic.contains('الْحَيَاةَ زِيَادَةً'), isTrue);
    expect(arabic.contains('الْمَوْتَ رَاحَةً'), isTrue);
    expect(item.notes!.contains('скорейш'), isFalse);
  });

  test('good_ending cautious source', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/good_ending.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.source, 'Хадис, Ахмад; признан хорошим рядом учёных');
    expect(item.source.contains('достоверный'), isFalse);
    expect(item.source.contains('Бухари'), isFalse);
  });

  test('pack008 catalog placement and uniqueness ru', () async {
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

    expect(sectionFor('help_in_worship'), 'after_prayer');
    expect(sectionFor('forgiveness_in_prayer'), 'after_prayer');
    expect(sectionFor('guidance_piety_chastity'), 'faith_steadfastness');
    expect(sectionFor('purification_of_soul'), 'faith_steadfastness');
    expect(sectionFor('steadfast_heart'), 'faith_steadfastness');
    expect(sectionFor('ask_for_allahs_love'), 'faith_steadfastness');
    expect(sectionFor('refuge_from_useless_knowledge'), 'work_study');
    expect(sectionFor('ask_for_paradise'), 'morning_evening');
    expect(sectionFor('religion_world_hereafter'), 'morning_evening');
    expect(sectionFor('good_ending'), 'morning_evening');

    final allIds = <String>[];
    for (final section in catalog.sections) {
      if (section.isFavorites) continue;
      allIds.addAll(section.items.map((e) => e.id));
    }
    for (final id in pack008Ids) {
      expect(allIds.where((x) => x == id).length, 1);
    }

    expect(catalog.titleFor('help_in_worship'), 'Помощь в поминании и поклонении');
    expect(catalog.titleFor('good_ending'), 'Просьба о благом завершении');
  });

  test('pack007 sample unchanged', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/before_eating.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic, 'بِسْمِ اللَّهِ');
    expect(item.repeat, 1);
  });
}
