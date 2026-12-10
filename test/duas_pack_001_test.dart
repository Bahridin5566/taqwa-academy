import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const ids = ['after_wudu', 'allahumma_antas_salam', 'la_ilaha_illallah_wahdahu'];

  for (final locale in ['ru', 'en', 'tg', 'uz']) {
    for (final id in ids) {
      test('loads $id for $locale', () async {
        final raw = await rootBundle.loadString(
          'assets/content/$locale/duas/items/$id.json',
        );
        final item = DuaItemContent.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
        expect(item.id, id);
        expect(item.isAvailable, isTrue);
        expect(item.entries.single.arabic, isNotEmpty);
        expect(item.entries.single.transliteration, isNotEmpty);
        expect(item.entries.single.translation, isNotEmpty);
        expect(item.source, isNotEmpty);
        expect(item.notes, isNotEmpty);
      });
    }
  }

  test('after_wudu has no repeat', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/after_wudu.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.repeat, isNull);
  });

  test('allahumma_antas_salam repeats once', () async {
    final raw = await rootBundle.loadString(
      'assets/content/ru/duas/items/allahumma_antas_salam.json',
    );
    final item = DuaItemContent.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(item.repeat, 1);
  });
}
