import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, dynamic> loadCatalog(String locale) {
    return jsonDecode(
          File('assets/content/$locale/duas/catalog.json').readAsStringSync(),
        )
        as Map<String, dynamic>;
  }

  Map<String, String> navigationTitles(Map<String, dynamic> catalog) {
    final result = <String, String>{};
    final sections = catalog['sections']! as List<dynamic>;
    for (final rawSection in sections) {
      final section = rawSection as Map<String, dynamic>;
      final sectionId = section['id']! as String;
      result['section:$sectionId'] = section['title']! as String;
      for (final rawItem in section['items']! as List<dynamic>) {
        final item = rawItem as Map<String, dynamic>;
        result['$sectionId/${item['id']}'] = item['title']! as String;
      }
    }
    return result;
  }

  test('dua catalogs have identical navigation structure in four locales', () {
    final reference = navigationTitles(loadCatalog('ru'));

    for (final locale in const ['tg', 'uz', 'en']) {
      final localized = navigationTitles(loadCatalog(locale));
      expect(localized.keys, reference.keys, reason: locale);
      expect(
        localized.values.every((title) => title.trim().isNotEmpty),
        isTrue,
        reason: locale,
      );
    }
  });

  test('non-Russian dua catalogs do not reuse Russian navigation titles', () {
    final russian = navigationTitles(loadCatalog('ru'));

    for (final locale in const ['tg', 'uz', 'en']) {
      final localized = navigationTitles(loadCatalog(locale));
      for (final entry in localized.entries) {
        expect(
          entry.value,
          isNot(russian[entry.key]),
          reason: '$locale/${entry.key}: ${entry.value}',
        );
      }
    }
  });

  test('Uzbek and English navigation contains no Cyrillic leakage', () {
    final cyrillic = RegExp(r'[А-Яа-яЁёҒғҚқҲҳҶҷӢӣӮӯ]');

    for (final locale in const ['uz', 'en']) {
      final localized = navigationTitles(loadCatalog(locale));
      for (final entry in localized.entries) {
        expect(
          entry.value,
          isNot(matches(cyrillic)),
          reason: '$locale/${entry.key}: ${entry.value}',
        );
      }
    }
  });

  test('Tajik navigation contains no mixed Latin fragments', () {
    final localized = navigationTitles(loadCatalog('tg'));
    final latin = RegExp(r'[A-Za-z]');

    for (final entry in localized.entries) {
      expect(
        entry.value,
        isNot(matches(latin)),
        reason: 'tg/${entry.key}: ${entry.value}',
      );
    }
  });

  test('Tajik full catalog label uses natural Tajik wording', () {
    final arb =
        jsonDecode(File('lib/l10n/app_tg.arb').readAsStringSync())
            as Map<String, dynamic>;
    expect(arb['duasFullCatalog'], 'Феҳристи пурра');
  });
}
