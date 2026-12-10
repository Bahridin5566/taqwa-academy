import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/core/catalog/learning_catalog.dart';
import 'package:taqwa_academy/core/l10n/fallback_localizations.dart';
import 'package:taqwa_academy/core/l10n/locale_service.dart';
import 'package:taqwa_academy/features/learning/data/learning_content_service.dart';
import 'package:taqwa_academy/features/learning/presentation/widgets/learning_content_block_view.dart';
import 'package:taqwa_academy/features/learning/domain/models/learning_content.dart';
import 'package:taqwa_academy/shared/data/learning_progress_repository.dart';

void main() {
  group('Scenario G — removed resources', () {
    test('daily_prayers_overview is not in catalog', () {
      final ids = LearningCatalog.availableResources.map((r) => r.id);
      expect(ids, isNot(contains('daily_prayers_overview')));
    });

    test('legacy progress cleanup keys exist in repository', () {
      expect(
        LearningProgressRepository.dailyPrayersOverviewResourceId,
        'daily_prayers_overview',
      );
    });
  });

  group('Scenario F — localization parity fixes', () {
    for (final code in ['tg', 'ru', 'en', 'uz']) {
      test('myNotes is unique in app_$code.arb', () {
        final raw = File('lib/l10n/app_$code.arb').readAsStringSync();
        final matches = 'myNotes'.allMatches(raw).length;
        expect(
          matches,
          1,
          reason: 'Duplicate myNotes key breaks book notes label',
        );
      });

      test('mySectionNotes exists in app_$code.arb', () {
        final map =
            jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync())
                as Map<String, dynamic>;
        expect(map.containsKey('mySectionNotes'), isTrue);
        expect((map['mySectionNotes'] as String).isNotEmpty, isTrue);
      });
    }

    test(
      'book notes panel string resolves to my-notes wording in ru',
      () async {
        await AppLocalizations.delegate.load(const Locale('ru'));
        final l10n = lookupAppLocalizations(const Locale('ru'));
        expect(l10n.myNotes, 'Мои заметки');
      },
    );
  });

  group('Scenario C — book note block accessibility', () {
    testWidgets('inline add-note button exposes tooltip', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ru'),
          supportedLocales: LocaleService.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            FallbackMaterialLocalizationsDelegate(),
            FallbackWidgetsLocalizationsDelegate(),
            FallbackCupertinoLocalizationsDelegate(),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: LearningContentBlockView(
              block: const LearningContentBlock(
                type: ContentBlockType.paragraph,
                text: 'Sample paragraph',
              ),
              index: 0,
              onAddNote: () {},
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byTooltip('Добавить заметку'), findsOneWidget);
    });
  });

  group('Scenario E — prayer course preparing', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('prayer course manifest is preparing with empty lessons', () async {
      final service = LearningContentService(locale: const Locale('ru'));
      final resource = await service.getResource(
        LearningCatalog.prayerCourseResourceId,
      );
      final lessons = await service.getLessons(resource.id);
      expect(resource.publicationStatus, 'preparing');
      expect(lessons, isEmpty);
    });
  });

  group('Lifecycle regression — learning content screen source', () {
    test('does not dispose external TextEditingController after sheet', () {
      final source =
          File(
            'lib/features/learning/presentation/screens/learning_content_screen.dart',
          ).readAsStringSync();
      expect(source.contains('NoteEditorSheet.show'), isTrue);
      expect(source.contains('TextEditingController();'), isFalse);
    });
  });
}
