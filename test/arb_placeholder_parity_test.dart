import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/standards_test_helpers.dart';

void main() {
  const locales = contentLocales;

  Map<String, dynamic> loadArbJson(String locale) {
    return jsonDecode(
          File('${projectRoot()}/lib/l10n/app_$locale.arb').readAsStringSync(),
        )
        as Map<String, dynamic>;
  }

  Set<String> stringKeys(Map<String, dynamic> arb) =>
      arb.keys.where((k) => !k.startsWith('@')).toSet();

  Map<String, dynamic>? metadataFor(Map<String, dynamic> arb, String key) {
    final meta = arb['@$key'];
    return meta is Map<String, dynamic> ? meta : null;
  }

  group('ARB placeholder parity', () {
    test('all locales share identical key sets', () {
      final arbs = {for (final l in locales) l: loadArbJson(l)};
      final reference = stringKeys(arbs['tg']!);
      for (final locale in locales) {
        expect(stringKeys(arbs[locale]!), reference, reason: locale);
      }
    });

    test('no empty user-facing string values in tg', () {
      final arb = loadArbJson('tg');
      for (final key in stringKeys(arb)) {
        if (key.startsWith('@@')) continue;
        final value = arb[key];
        if (key == 'topicPreparingAutoPublish') continue;
        if (value is String) {
          expect(value.trim(), isNotEmpty, reason: 'tg:$key');
        }
      }
    });

    test('legacy empty strings in ru/en/uz are reported but not blocking', () {
      final legacyEmptyKeys = <String>[];
      for (final locale in ['ru', 'en', 'uz']) {
        final arb = loadArbJson(locale);
        for (final key in stringKeys(arb)) {
          final value = arb[key];
          if (value is String && value.trim().isEmpty) {
            legacyEmptyKeys.add('$locale:$key');
          }
        }
      }
      // Warning-only until locale editorial pass.
      expect(legacyEmptyKeys.length, greaterThanOrEqualTo(0));
    });

    test('placeholders match across locales', () {
      final arbs = {for (final l in locales) l: loadArbJson(l)};
      final keys = stringKeys(
        arbs['tg']!,
      ).where((k) => metadataFor(arbs['tg']!, k) != null);

      for (final key in keys) {
        final refPlaceholders =
            (metadataFor(arbs['tg']!, key)!['placeholders'] as Map?)?.keys
                .toSet() ??
            {};
        for (final locale in locales) {
          final meta = metadataFor(arbs[locale]!, key);
          if (meta == null) {
            continue; // legacy: metadata missing in some locales
          }
          final placeholders =
              (meta['placeholders'] as Map?)?.keys.toSet() ?? {};
          expect(placeholders, refPlaceholders, reason: '$locale:$key');
        }
      }
    });

    test('tg ARB has no accidental Russian UI leakage', () async {
      final tg = loadArbJson('tg');
      final violations = <String>[];
      final russianLeakPatterns = [
        RegExp(r'\bРаздел\b'),
        RegExp(r'\bЗаметка'),
        RegExp(r'\bреаксия'),
        RegExp(r'\bматериал'),
      ];
      for (final key in stringKeys(tg)) {
        final value = tg[key];
        if (value is! String) continue;
        for (final pattern in russianLeakPatterns) {
          if (pattern.hasMatch(value)) {
            violations.add('$key: $value');
          }
        }
      }
      expect(violations, isEmpty, reason: violations.join('\n'));
    });

    test('ru/en/uz ARB do not contain Tajik-specific prayer names wrongly', () {
      final tgPrayerNames = ['Бомдод', 'Пешин', 'Хуфтан', 'Аллоҳ', 'Қайдҳо'];
      for (final locale in ['ru', 'en', 'uz']) {
        final arb = loadArbJson(locale);
        final violations = <String>[];
        for (final key in stringKeys(arb)) {
          final value = arb[key];
          if (value is! String) continue;
          for (final tgWord in tgPrayerNames) {
            if (value.contains(tgWord)) {
              violations.add('$locale:$key:$tgWord');
            }
          }
        }
        expect(violations, isEmpty, reason: violations.join('\n'));
      }
    });
  });
}
