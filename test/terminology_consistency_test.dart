import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/core/standards/terminology_service.dart';

import 'support/standards_test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    TerminologyService.resetForTest();
    await TerminologyService.load();
  });

  group('terminology.json structure', () {
    test('is valid and registered in pubspec', () {
      expectTerminologyAssetRegistered();
      final service = TerminologyService.load();
      return service.then((s) {
        expect(s.data['schemaVersion'], 1);
        expect(s.terms, isNotEmpty);
      });
    });

    test('conceptIds are unique', () async {
      final service = await TerminologyService.load();
      final ids = service.terms.map((t) => t['conceptId']).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('approved terms have all four locale forms', () async {
      final service = await TerminologyService.load();
      final missing = <String>[];
      for (final term in service.enforceableTerms()) {
        final id = term['conceptId'] as String;
        final forms = term['forms'];
        if (forms is Map && forms.isNotEmpty) {
          for (final locale in contentLocales) {
            final localeForms = forms[locale];
            if (localeForms is! Map) {
              missing.add('$id:$locale:forms');
              continue;
            }
            if ((localeForms['singular'] as String?)?.isEmpty ?? true) {
              missing.add('$id:$locale:singular');
            }
          }
          continue;
        }
        for (final locale in contentLocales) {
          final value = term[locale];
          if (value is! String || value.trim().isEmpty) {
            missing.add('$id:$locale');
          }
        }
      }
      expect(missing, isEmpty, reason: 'Missing locale forms: $missing');
    });

    test('user_note has tg singular and plural', () async {
      final service = await TerminologyService.load();
      expect(service.singularForm('user_note', 'tg'), 'Қайд');
      expect(service.pluralForm('user_note', 'tg'), 'Қайдҳо');
    });

    test(
      'reports requiresReligiousReview terms without failing build',
      () async {
        final service = await TerminologyService.load();
        final pending = service.religiousReviewTerms();
        expect(pending.map((t) => t['conceptId']), contains('witr'));
        // Diagnostic only — not a failure.
        for (final term in pending) {
          expect(term['status'], 'requiresReligiousReview');
        }
      },
    );
  });

  group('forbidden variants in tg ARB and content', () {
    test('user_note UI keys do not use forbidden note labels', () async {
      final service = await TerminologyService.load();
      final forbidden =
          service.forbiddenVariants('user_note')['tg'] ?? tgUserNoteForbidden;
      final arb = await loadArb('tg');
      final violations = <String>[];

      for (final key in tgUserNoteUiKeys) {
        if (tgUserNoteKeyAllowlist.contains(key)) continue;
        final value = arb[key];
        if (value == null) continue;
        for (final bad in forbidden) {
          if (value.contains(bad)) {
            violations.add('$key contains "$bad"');
          }
        }
      }
      expect(violations, isEmpty, reason: violations.join('\n'));
    });

    test('blocking tg UI Russianisms are absent from app_tg.arb', () async {
      final arb = await loadArb('tg');
      final violations = <String>[];
      for (final key in arbStringKeys(arb)) {
        final value = arb[key]!;
        for (final entry in tgBlockingReplacements.entries) {
          if (value.contains(entry.key)) {
            violations.add('$key: "${entry.key}" → use "${entry.value}"');
          }
        }
      }
      expect(violations, isEmpty, reason: violations.join('\n'));
    });

    test(
      'enforceable forbiddenVariants absent from tg ARB string values',
      () async {
        final service = await TerminologyService.load();
        final arb = await loadArb('tg');
        final violations = <String>[];

        for (final term in service.enforceableTerms()) {
          final conceptId = term['conceptId'] as String;
          if (conceptId == 'user_note') continue; // scoped check above
          final forbidden = service.forbiddenVariants(conceptId)['tg'] ?? [];
          if (forbidden.isEmpty) continue;
          for (final key in arbStringKeys(arb)) {
            if (_isEducationalArbKey(key)) continue;
            final value = arb[key]!;
            for (final bad in forbidden) {
              if (value.contains(bad)) {
                violations.add('$conceptId @ $key: "$bad"');
              }
            }
          }
        }
        expect(violations, isEmpty, reason: violations.join('\n'));
      },
    );
  });
}

bool _isEducationalArbKey(String key) {
  const prefixes = [
    'patience',
    'practice',
    'devPath',
    'devGoal',
    'relatedChapter',
  ];
  if (prefixes.any(key.startsWith)) return true;
  return key.endsWith('Body') ||
      key.endsWith('Desc') ||
      key.endsWith('Text') ||
      key.endsWith('Response') ||
      key.endsWith('Meaning');
}
