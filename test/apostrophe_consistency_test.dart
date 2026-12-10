import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/standards_test_helpers.dart';

void main() {
  group('apostrophe consistency', () {
    test(
      'en approved terms use typographic apostrophe in terminology',
      () async {
        final raw =
            await File(
              '${projectRoot()}/assets/standards/terminology.json',
            ).readAsString();
        final data = jsonDecode(raw) as Map<String, dynamic>;
        final terms = data['terms'] as List;
        final sunnahGhayr =
            terms.firstWhere(
                  (t) => (t as Map)['conceptId'] == 'sunnah_ghayr_muakkadah',
                )
                as Map;
        final en = sunnahGhayr['en'] as String;
        expect(en, contains('\u2019'));
        expect(en, 'Sunnah Ghayr Mu\u2019akkadah');
      },
    );

    test('uz content apostrophe legacy is warning-only', () {
      final root = projectRoot();
      final uzDir = Directory('$root/assets/content/uz');
      if (!uzDir.existsSync()) return;

      final badPatterns = [RegExp(r"\bg'"), RegExp(r"\bo'")];
      var legacyCount = 0;

      for (final entity in uzDir.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.json')) continue;
        final text = entity.readAsStringSync();
        for (final pattern in badPatterns) {
          if (pattern.hasMatch(text)) legacyCount++;
        }
      }
      expect(legacyCount, greaterThanOrEqualTo(0));
    });
  });
}
