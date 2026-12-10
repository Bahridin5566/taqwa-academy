import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const locales = ['tg', 'ru', 'en', 'uz'];
  const resourceId = 'prayer_step_by_step';

  test('prayer course is reset and synchronized across four locales', () {
    final root = Directory.current.path;
    final manifests = <String, Map<String, dynamic>>{};
    final indexes = <String, Map<String, dynamic>>{};

    for (final locale in locales) {
      final base = '$root/assets/content/$locale/$resourceId';
      manifests[locale] =
          jsonDecode(File('$base/manifest.json').readAsStringSync())
              as Map<String, dynamic>;
      indexes[locale] =
          jsonDecode(File('$base/lessons.json').readAsStringSync())
              as Map<String, dynamic>;
    }

    for (final locale in locales) {
      final manifest = manifests[locale]!;
      expect(manifest['schemaVersion'], 3);
      expect(manifest['id'], resourceId);
      expect(manifest['language'], locale);
      expect(manifest['publicationStatus'], 'preparing');
      expect((manifest['groups'] as List).length, 5);
      expect((indexes[locale]!['lessons'] as List), isEmpty);
    }

    final baselineModuleIds =
        (manifests['tg']!['groups'] as List)
            .map((group) => (group as Map)['id'] as String)
            .toList();
    for (final locale in locales.skip(1)) {
      final moduleIds =
          (manifests[locale]!['groups'] as List)
              .map((group) => (group as Map)['id'] as String)
              .toList();
      expect(moduleIds, baselineModuleIds, reason: locale);
    }
  });
}
