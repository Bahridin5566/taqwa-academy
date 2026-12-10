import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pack013Ids = [
    'after_prayer_istighfar',
    'after_prayer_tahlil_no_preventer',
    'after_prayer_tahlil_full_praise',
    'after_prayer_tasbih_33_33_34',
    'after_prayer_tasbih_complete_100',
    'ayat_al_kursi_after_prayer',
    'protective_surahs_after_prayer',
    'after_prayer_refuge_disbelief_poverty_grave',
    'fajr_tahlil_ten',
    'maghrib_tahlil_ten',
  ];

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack013Ids) {
      test('pack013 loads $id for $locale', () async {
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
      });
    }
  }

  test('pack013 repeat values for simple cards', () async {
    final checks = <String, int>{
      'after_prayer_istighfar': 3,
      'after_prayer_tahlil_no_preventer': 1,
      'after_prayer_tahlil_full_praise': 1,
      'ayat_al_kursi_after_prayer': 1,
      'after_prayer_refuge_disbelief_poverty_grave': 1,
      'fajr_tahlil_ten': 10,
      'maghrib_tahlil_ten': 10,
    };
    for (final entry in checks.entries) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/${entry.key}.json',
      );
      final item = DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      expect(item.repeat, entry.value, reason: entry.key);
    }
  });

  test('after_prayer_istighfar distinct from allahumma_antas_salam', () async {
    final istighfarRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_prayer_istighfar.json',
    );
    final salamRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/allahumma_antas_salam.json',
    );
    final istighfar = DuaItemContent.fromJson(
      jsonDecode(istighfarRaw) as Map<String, dynamic>,
    );
    final salam = DuaItemContent.fromJson(
      jsonDecode(salamRaw) as Map<String, dynamic>,
    );
    expect(istighfar.entries.single.arabic, 'أَسْتَغْفِرُ اللَّهَ');
    expect(istighfar.entries.single.arabic.contains('اللَّهُمَّ أَنْتَ السَّلَامُ'), isFalse);
    expect(istighfar.id, isNot(salam.id));
  });

  test('after_prayer_tahlil_no_preventer full text', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_prayer_tahlil_no_preventer.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('وَلَا مُعْطِيَ لِمَا مَنَعْتَ'), isTrue);
    expect(arabic.contains('اللَّهُمَّ لَا مَانِعَ لِمَا أَعْطَيْتَ'), isTrue);
  });

  test('after_prayer_tahlil_full_praise complete text', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_prayer_tahlil_full_praise.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ'), isTrue);
    expect(arabic.contains('وَلَا نَعْبُدُ إِلَّا إِيَّاهُ'), isTrue);
    expect(arabic.contains('وَلَوْ كَرِهَ الْكَافِرُونَ'), isTrue);
  });

  test('after_prayer_tasbih_33_33_34 entry repeats', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_prayer_tasbih_33_33_34.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.length, 3);
    expect(item.entries[0].repeat, 33);
    expect(item.entries[1].repeat, 33);
    expect(item.entries[2].repeat, 34);
    expect(item.entries[0].arabic, 'سُبْحَانَ اللَّهِ');
    expect(item.entries[1].arabic, 'الْحَمْدُ لِلَّهِ');
    expect(item.entries[2].arabic, 'اللَّهُ أَكْبَرُ');
  });

  test('after_prayer_tasbih_complete_100 entry repeats', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_prayer_tasbih_complete_100.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.length, 4);
    expect(item.entries[0].repeat, 33);
    expect(item.entries[1].repeat, 33);
    expect(item.entries[2].repeat, 33);
    expect(item.entries[3].repeat, 1);
    expect(
      item.entries[3].arabic.contains('لَا إِلَهَ إِلَّا اللَّهُ'),
      isTrue,
    );
  });

  test('tasbih schemes remain separate IDs', () async {
    final scheme1Raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_prayer_tasbih_33_33_34.json',
    );
    final scheme2Raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_prayer_tasbih_complete_100.json',
    );
    final scheme1 = DuaItemContent.fromJson(
      jsonDecode(scheme1Raw) as Map<String, dynamic>,
    );
    final scheme2 = DuaItemContent.fromJson(
      jsonDecode(scheme2Raw) as Map<String, dynamic>,
    );
    expect(scheme1.id, isNot(scheme2.id));
    expect(scheme1.entries.length, isNot(scheme2.entries.length));
  });

  test('ayat_al_kursi_after_prayer full ayah preserved', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/ayat_al_kursi_after_prayer.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ'), isTrue);
    expect(arabic.contains('ۚ'), isTrue);
    expect(item.repeat, 1);
  });

  test('protective_surahs_after_prayer vs morning_three_surahs', () async {
    final prayerRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/protective_surahs_after_prayer.json',
    );
    final morningRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/morning_three_surahs.json',
    );
    final prayer = DuaItemContent.fromJson(
      jsonDecode(prayerRaw) as Map<String, dynamic>,
    );
    final morning = DuaItemContent.fromJson(
      jsonDecode(morningRaw) as Map<String, dynamic>,
    );
    expect(prayer.entries.length, 3);
    for (final entry in prayer.entries) {
      expect(entry.repeat, 1);
    }
    for (final entry in morning.entries) {
      expect(entry.repeat, 3);
    }
    expect(
      prayer.entries[0].arabic,
      morning.entries[0].arabic,
    );
    expect(prayer.id, isNot(morning.id));
  });

  test('after_prayer_refuge_disbelief_poverty_grave three protections', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_prayer_refuge_disbelief_poverty_grave.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('الْكُفْرِ'), isTrue);
    expect(arabic.contains('وَالْفَقْرِ'), isTrue);
    expect(arabic.contains('عَذَابِ الْقَبْرِ'), isTrue);
  });

  test('fajr and maghrib tahlil ten remain separate', () async {
    final fajrRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/fajr_tahlil_ten.json',
    );
    final maghribRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/maghrib_tahlil_ten.json',
    );
    final fajr = DuaItemContent.fromJson(
      jsonDecode(fajrRaw) as Map<String, dynamic>,
    );
    final maghrib = DuaItemContent.fromJson(
      jsonDecode(maghribRaw) as Map<String, dynamic>,
    );
    expect(fajr.repeat, 10);
    expect(maghrib.repeat, 10);
    expect(fajr.entries.single.arabic, maghrib.entries.single.arabic);
    expect(fajr.entries.single.arabic.contains('يُحْيِي وَيُمِيتُ'), isTrue);
    expect(fajr.id, isNot(maghrib.id));
    expect(fajr.source.contains('фаджр'), isTrue);
    expect(maghrib.source.contains('магриб'), isTrue);
  });

  test('pack013 catalog placement in after_prayer', () async {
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

    for (final id in pack013Ids) {
      expect(sectionFor(id), 'after_prayer', reason: id);
    }

    final section = catalog.sections.firstWhere((s) => s.id == 'after_prayer');
    final ids = section.items.map((e) => e.id).toList();

    expect(ids.indexOf('after_prayer_istighfar'), 0);
    expect(ids.indexOf('maghrib_tahlil_ten'), 9);
    expect(ids.contains('allahumma_antas_salam'), isTrue);
    expect(ids.contains('help_in_worship'), isTrue);

    expect(
      catalog.titleFor('after_prayer_tasbih_33_33_34'),
      'Тасбих после намаза: 33, 33 и 34',
    );
  });

  test('pack012 sample unchanged', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/tashahhud_ibn_masud.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic.contains('عَبْدُهُ وَرَسُولُهُ'), isTrue);
  });

  test('allahumma_antas_salam and help_in_worship unchanged', () async {
    final salamRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/allahumma_antas_salam.json',
    );
    final helpRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/help_in_worship.json',
    );
    final salam = DuaItemContent.fromJson(
      jsonDecode(salamRaw) as Map<String, dynamic>,
    );
    final help = DuaItemContent.fromJson(
      jsonDecode(helpRaw) as Map<String, dynamic>,
    );
    expect(
      salam.entries.single.arabic.contains('اللَّهُمَّ أَنْتَ السَّلَامُ'),
      isTrue,
    );
    expect(help.entries.single.arabic.contains('اللَّهُمَّ أَعِنِّي'), isTrue);
  });
}
