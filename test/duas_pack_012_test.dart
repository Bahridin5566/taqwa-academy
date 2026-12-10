import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pack012Ids = [
    'tashahhud_ibn_masud',
    'salawat_ibrahimiyya',
    'salawat_abu_humayd',
    'before_salam_sin_and_debt',
    'before_salam_tawhid_forgiveness',
    'before_salam_greatest_name',
    'before_salam_mannan_paradise',
    'witr_qunut_hasan',
    'witr_qunut_hanafi',
    'after_witr_subhanal_malikil_quddus',
  ];

  const repeatOneIds = [
    'tashahhud_ibn_masud',
    'salawat_ibrahimiyya',
    'salawat_abu_humayd',
    'before_salam_sin_and_debt',
    'before_salam_tawhid_forgiveness',
    'before_salam_greatest_name',
    'before_salam_mannan_paradise',
    'witr_qunut_hasan',
    'witr_qunut_hanafi',
  ];

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in pack012Ids) {
      test('pack012 loads $id for $locale', () async {
        final raw = await rootBundle.loadString(
          'assets/content/$locale/duas/items/$id.json',
        );
        final item = DuaItemContent.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
        expect(item.id, id);
        expect(item.isAvailable, isTrue);
        expect(item.entries.single.arabic, isNotEmpty);
        expect(item.entries.single.translation, isNotEmpty);
        expect(item.source, isNotEmpty);
        expect(item.notes, isNotEmpty);
      });
    }
  }

  test('pack012 repeat values', () async {
    for (final id in repeatOneIds) {
      final raw = await rootBundle.loadString(
        'assets/content/ru/duas/items/$id.json',
      );
      final item = DuaItemContent.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      expect(item.repeat, 1, reason: id);
    }

    final afterWitrRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_witr_subhanal_malikil_quddus.json',
    );
    final afterWitr = DuaItemContent.fromJson(
      jsonDecode(afterWitrRaw) as Map<String, dynamic>,
    );
    expect(afterWitr.repeat, 3);
  });

  test('tashahhud_ibn_masud full testimony preserved', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/tashahhud_ibn_masud.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('وَالصَّلَوَاتُ وَالطَّيِّبَاتُ'), isTrue);
    expect(arabic.contains('السَّلَامُ عَلَيْكَ أَيُّهَا النَّبِيُّ'), isTrue);
    expect(arabic.contains('عَبْدُهُ وَرَسُولُهُ'), isTrue);
    expect(arabic.contains('صَلِّ'), isFalse);
  });

  test('salawat variants remain separate', () async {
    final ibrahimRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/salawat_ibrahimiyya.json',
    );
    final abuHumaydRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/salawat_abu_humayd.json',
    );
    final ibrahim = DuaItemContent.fromJson(
      jsonDecode(ibrahimRaw) as Map<String, dynamic>,
    );
    final abuHumayd = DuaItemContent.fromJson(
      jsonDecode(abuHumaydRaw) as Map<String, dynamic>,
    );
    expect(ibrahim.entries.single.arabic.contains('اللَّهُمَّ بَارِكْ'), isTrue);
    expect(
      ibrahim.entries.single.arabic.split('إِنَّكَ حَمِيدٌ مَجِيدٌ').length,
      3,
    );
    expect(
      abuHumayd.entries.single.arabic.contains('وَأَزْوَاجِهِ وَذُرِّيَّتِهِ'),
      isTrue,
    );
    expect(ibrahim.id, isNot(abuHumayd.id));
  });

  test('before_salam_sin_and_debt two protections', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/before_salam_sin_and_debt.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    final arabic = item.entries.single.arabic;
    expect(arabic.contains('الْمَأْثَمِ'), isTrue);
    expect(arabic.contains('الْمَغْرَمِ'), isTrue);
  });

  test('before_salam_tawhid_forgiveness and greatest_name distinct', () async {
    final tawhidRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/before_salam_tawhid_forgiveness.json',
    );
    final greatestRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/before_salam_greatest_name.json',
    );
    final tawhid = DuaItemContent.fromJson(
      jsonDecode(tawhidRaw) as Map<String, dynamic>,
    );
    final greatest = DuaItemContent.fromJson(
      jsonDecode(greatestRaw) as Map<String, dynamic>,
    );
    expect(tawhid.entries.single.arabic.contains('الْوَاحِدُ الْأَحَدُ الصَّمَدُ'), isTrue);
    expect(tawhid.entries.single.arabic.contains('أَنْ تَغْفِرَ لِي ذُنُوبِي'), isTrue);
    expect(greatest.entries.single.arabic.contains('بِأَنِّي أَشْهَدُ'), isTrue);
    expect(greatest.entries.single.arabic.endsWith('أَحَدٌ'), isTrue);
    expect(greatest.entries.single.arabic.contains('أَنْ تَغْفِرَ لِي'), isFalse);
    expect(tawhid.id, isNot(greatest.id));
  });

  test('before_salam_mannan_paradise distinct from ask_for_paradise', () async {
    final mannanRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/before_salam_mannan_paradise.json',
    );
    final askRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/ask_for_paradise.json',
    );
    final mannan = DuaItemContent.fromJson(
      jsonDecode(mannanRaw) as Map<String, dynamic>,
    );
    final ask = DuaItemContent.fromJson(
      jsonDecode(askRaw) as Map<String, dynamic>,
    );
    expect(mannan.entries.single.arabic.contains('يَا حَيُّ يَا قَيُّومُ'), isTrue);
    expect(mannan.id, isNot(ask.id));
    expect(mannan.entries.single.arabic, isNot(ask.entries.single.arabic));
  });

  test('witr qunut variants remain separate', () async {
    final hasanRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/witr_qunut_hasan.json',
    );
    final hanafiRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/witr_qunut_hanafi.json',
    );
    final hasan = DuaItemContent.fromJson(
      jsonDecode(hasanRaw) as Map<String, dynamic>,
    );
    final hanafi = DuaItemContent.fromJson(
      jsonDecode(hanafiRaw) as Map<String, dynamic>,
    );
    expect(hasan.entries.single.arabic.contains('وَقِنِي شَرَّ مَا قَضَيْتَ'), isTrue);
    expect(hanafi.entries.single.arabic.contains('إِنَّا نَسْتَعِينُكَ'), isTrue);
    expect(hasan.id, isNot(hanafi.id));
    expect(
      hanafi.source.contains('ханафит'),
      isTrue,
    );
    expect(
      hanafi.source.toLowerCase().contains('пророк'),
      isFalse,
    );
  });

  test('after_witr_subhanal_malikil_quddus exact text', () async {
    final afterWitrRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_witr_subhanal_malikil_quddus.json',
    );
    final holyLordRaw = await rootBundle.loadString(
      'assets/content/ru/duas/items/ruku_sujud_holy_lord.json',
    );
    final afterWitr = DuaItemContent.fromJson(
      jsonDecode(afterWitrRaw) as Map<String, dynamic>,
    );
    final holyLord = DuaItemContent.fromJson(
      jsonDecode(holyLordRaw) as Map<String, dynamic>,
    );
    expect(afterWitr.entries.single.arabic, 'سُبْحَانَ الْمَلِكِ الْقُدُّوسِ');
    expect(afterWitr.entries.single.arabic.contains('رَبِّ الْمَلَائِكَةِ'), isFalse);
    expect(afterWitr.id, isNot(holyLord.id));
  });

  test('pack012 catalog placement in prayer_mosque', () async {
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

    for (final id in pack012Ids) {
      expect(sectionFor(id), 'prayer_mosque', reason: id);
    }

    final section = catalog.sections.firstWhere((s) => s.id == 'prayer_mosque');
    final ids = section.items.map((e) => e.id).toList();

    expect(
      ids.indexOf('tashahhud_ibn_masud'),
      greaterThan(ids.indexOf('between_prostrations_full')),
    );
    expect(
      ids.indexOf('four_trials_after_tashahhud'),
      greaterThan(ids.indexOf('after_witr_subhanal_malikil_quddus')),
    );
    expect(ids.where((id) => id == 'four_trials_after_tashahhud').length, 1);

    expect(
      catalog.titleFor('salawat_ibrahimiyya'),
      'Салават Ибрахимийя',
    );
    expect(
      catalog.titleFor('witr_qunut_hanafi'),
      'Кунут витра, принятый в ханафитском мазхабе',
    );
  });

  test('pack011 sample unchanged', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/prayer_opening_praise.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.entries.single.arabic.contains('وَتَعَالَى جَدُّكَ'), isTrue);
  });
}
