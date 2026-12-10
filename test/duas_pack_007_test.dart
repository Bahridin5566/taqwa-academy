import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pack007Ids = [
    'before_eating',
    'after_eating_provision',
    'after_eating_abundant_praise',
    'after_drinking',
    'iftar_at_host',
    'gathering_expiation',
    'newlywed_blessing',
    'love_for_allah_response',
    'hearing_rooster',
    'hearing_donkey',
  ];

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack007Ids) {
      test('pack007 loads $id for $locale', () async {
        final raw = await rootBundle.loadString(
          'assets/content/$locale/duas/items/$id.json',
        );
        final item = DuaItemContent.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
        expect(item.id, id);
        expect(item.isAvailable, isTrue);
        expect(item.entries, isNotEmpty);

        if (id == 'love_for_allah_response') {
          expect(item.entries.length, 2);
          expect(item.entries[0].arabic, 'إِنِّي أُحِبُّكَ فِي اللَّهِ');
          expect(item.entries[1].arabic, 'أَحَبَّكَ الَّذِي أَحْبَبْتَنِي لَهُ');
          expect(item.source, isEmpty);
        } else {
          expect(item.entries.single.arabic, isNotEmpty);
          expect(item.source, isNotEmpty);
          expect(item.notes, isNotEmpty);
        }
      });
    }
  }

  test('before_eating contains only bismillah', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/before_eating.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic, 'بِسْمِ اللَّهِ');
    expect(item.repeat, 1);
  });

  test('forgot_bismillah unchanged from pack002', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/forgot_bismillah.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(
      item.entries.single.arabic,
      'بِسْمِ اللَّهِ فِي أَوَّلِهِ وَآخِرِهِ',
    );
    expect(item.source, 'Хадис, ат-Тирмизи, № 1858; достоверный');
  });

  test('after_eating_provision full text preserved', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_eating_provision.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(
      item.entries.single.arabic.contains('مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ'),
      isTrue,
    );
    expect(item.repeat, 1);
  });

  test('after_eating_abundant_praise ends with rabbana', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_eating_abundant_praise.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic.endsWith('رَبَّنَا'), isTrue);
    expect(item.entries.single.arabic.contains('غَيْرَ مَكْفِيٍّ'), isTrue);
  });

  test('after_drinking contains only alhamdulillah', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_drinking.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic, 'الْحَمْدُ لِلَّهِ');
  });

  test('iftar_at_host has three blessings', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/iftar_at_host.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('أَفْطَرَ عِنْدَكُمُ الصَّائِمُونَ'), isTrue);
    expect(arabic.contains('وَأَكَلَ طَعَامَكُمُ الْأَبْرَارُ'), isTrue);
    expect(arabic.contains('وَصَلَّتْ عَلَيْكُمُ الْمَلَائِكَةُ'), isTrue);
  });

  test('gathering_expiation full text preserved', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/gathering_expiation.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا أَنْتَ'), isTrue);
    expect(arabic.contains('أَسْتَغْفِرُكَ وَأَتُوبُ إِلَيْكَ'), isTrue);
  });

  test('newlywed_blessing contains baynakuma', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/newlywed_blessing.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic.contains('بَيْنَكُمَا'), isTrue);
    expect(item.entries.single.arabic.contains('بَارَكَ اللَّهُ لَكَ'), isTrue);
  });

  test('hearing_rooster notes clarify formula status', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/hearing_rooster.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.notes!.contains('не установлена'), isTrue);
    expect(item.repeat, isNull);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    expect(decoded.containsKey('repeat'), isFalse);
  });

  test('hearing_donkey distinct from anger_refuge', () async {
    final donkeyRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/hearing_donkey.json',
    );
    final angerRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/anger_refuge.json',
    );
    final donkey = DuaItemContent.fromJson(
      jsonDecode(donkeyRaw) as Map<String, dynamic>,
    );
    final anger = DuaItemContent.fromJson(
      jsonDecode(angerRaw) as Map<String, dynamic>,
    );
    expect(donkey.id, isNot(anger.id));
    expect(donkey.entries.single.arabic, anger.entries.single.arabic);
    expect(donkey.notes, isNot(anger.notes));
  });

  test('pack007 catalog placement and uniqueness ru', () async {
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

    expect(sectionFor('before_eating'), 'food_drink');
    expect(sectionFor('after_eating_provision'), 'food_drink');
    expect(sectionFor('after_eating_abundant_praise'), 'food_drink');
    expect(sectionFor('after_drinking'), 'food_drink');
    expect(sectionFor('iftar_at_host'), 'food_drink');
    expect(sectionFor('gathering_expiation'), 'communication_gatherings');
    expect(sectionFor('love_for_allah_response'), 'communication_gatherings');
    expect(sectionFor('newlywed_blessing'), 'family');
    expect(sectionFor('hearing_rooster'), 'daily_states');
    expect(sectionFor('hearing_donkey'), 'daily_states');

    final allIds = <String>[];
    for (final section in catalog.sections) {
      if (section.isFavorites) continue;
      allIds.addAll(section.items.map((e) => e.id));
    }
    for (final id in pack007Ids) {
      expect(allIds.where((x) => x == id).length, 1);
    }

    expect(sectionFor('visiting_guests'), 'food_drink');
    expect(sectionFor('after_meal_treat'), 'food_drink');
  });

  test('pack006 sample unchanged', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/pain_in_body.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.length, 2);
    expect(item.entries[0].repeat, 3);
  });
}
