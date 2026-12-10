import 'package:flutter_test/flutter_test.dart';

import 'support/standards_test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Tajik Unicode and UI forms', () {
    test('app_tg.arb avoids blocking Russianisms', () async {
      final arb = await loadArb('tg');
      final violations = <String>[];
      for (final key in arbStringKeys(arb)) {
        final value = arb[key]!;
        for (final entry in tgBlockingReplacements.entries) {
          if (value.contains(entry.key)) {
            violations.add('$key: ${entry.key}');
          }
        }
      }
      expect(violations, isEmpty, reason: violations.join('\n'));
    });

    test('user note keys use Қайд terminology', () async {
      final arb = await loadArb('tg');
      for (final key in tgUserNoteUiKeys) {
        final value = arb[key];
        if (value == null) continue;
        final lower = value;
        expect(
          lower.contains('Қайд') ||
              lower.contains('қайд') ||
              lower.contains('Худсанҷӣ') ||
              lower.contains('худсанҷӣ'),
          isTrue,
          reason:
              '$key should reference қайд or approved reflection term: $value',
        );
      }
    });

    test('tg JSON content has no Заметка/Раздел leakage', () {
      final violations = <String>[];
      for (final file in tgUserContentJsonFiles()) {
        final text = file.readAsStringSync();
        if (text.contains('Заметка') || text.contains('Раздел')) {
          violations.add(file.path);
        }
      }
      expect(violations, isEmpty, reason: violations.join('\n'));
    });

    test('tg ARB uses Tajik letters in key Islamic terms', () async {
      final arb = await loadArb('tg');
      final samples = {'hanafiPosition': 'ҳ', 'devAreaCharacterDesc': 'қ'};
      for (final entry in samples.entries) {
        final value = arb[entry.key];
        if (value == null) continue;
        expect(value.contains(entry.value), isTrue, reason: entry.key);
      }
    });
  });
}
