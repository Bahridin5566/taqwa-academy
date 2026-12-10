import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/l10n/fallback_localizations.dart';
import 'package:taqwa_academy/core/l10n/locale_service.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/navigation/resource_navigator.dart';
import 'package:taqwa_academy/features/development/data/development_catalog.dart';
import 'package:taqwa_academy/features/journal/data/heart_journal_repository.dart';
import 'package:taqwa_academy/features/journal/presentation/screens/heart_journal_entry_screen.dart';
import 'package:taqwa_academy/features/journal/presentation/screens/heart_journal_screen.dart';
import 'package:taqwa_academy/shared/data/notes_repository.dart';
import 'package:taqwa_academy/shared/domain/learning_note.dart';

import 'support/heart_journal_test_helpers.dart';

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

class _CapturingResourceNavigator extends ResourceNavigator {
  _CapturingResourceNavigator()
    : super(
        learningNavigatorKey: GlobalKey<NavigatorState>(),
        onSwitchToLearningTab: () {},
      );

  final opened = <LearningPositionRouteArgs>[];

  @override
  void openPosition({required String resourceId, required String positionId}) {
    opened.add(
      LearningPositionRouteArgs(resourceId: resourceId, positionId: positionId),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

Future<AppDependencies> depsFor({
  Locale locale = const Locale('ru'),
  NotesRepository? notesRepository,
  HeartJournalRepository? heartJournalRepository,
  Map<String, Object>? initialPrefs,
  bool loadTopicsCatalog = false,
}) async {
  SharedPreferences.setMockInitialValues(initialPrefs ?? {});
  final prefs = await SharedPreferences.getInstance();
  return buildHeartJournalTestDependencies(
    prefs: prefs,
    locale: locale,
    notesRepository: notesRepository,
    heartJournalRepository: heartJournalRepository,
    loadTopicsCatalog: loadTopicsCatalog,
  );
}

  Widget wrap({
    required Widget child,
    required AppDependencies deps,
    Locale locale = const Locale('ru'),
    Map<String, WidgetBuilder>? routes,
    NavigatorObserver? observer,
  }) {
    return MaterialApp(
      locale: locale,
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
      home: child,
      navigatorObservers: observer == null ? const [] : [observer],
      routes: routes ?? const {},
    );
  }

  group('HeartJournalScreen widget', () {
    testWidgets('empty state shows create and daily question actions', (
      tester,
    ) async {
      final deps = await depsFor();
      await tester.pumpWidget(
        wrap(child: HeartJournalScreen(deps: deps), deps: deps),
      );
      await tester.pumpAndSettle();

      expect(find.text('Дневник пока пуст'), findsOneWidget);
      expect(find.text('Создать первую запись'), findsOneWidget);
      expect(find.text('Ответить на вопрос дня'), findsOneWidget);
    });

    testWidgets('filter chips switch between all three filters', (
      tester,
    ) async {
      final notes = NotesRepository.inMemory();
      await notes.insertNote(
        LearningNote(
          positionId: '01-sidq',
          positionTitle: 'Chapter note',
          text: 'Note body',
          createdAt: DateTime(2026, 1, 1),
        ),
      );
      final heartJournal = HeartJournalRepository.inMemory();
      await heartJournal.saveFreeEntry(answer: 'Free body', locale: 'ru');

      final deps = await depsFor(
        notesRepository: notes,
        heartJournalRepository: heartJournal,
        initialPrefs: {
          'development_self_reflections': jsonEncode([
            {
              'id': '1',
              'date': DateTime(2026, 1, 2).toIso8601String(),
              'goalId': DevelopmentCatalog.goalDevelopPatience,
              'promptId': 'patience_daily_day1',
              'answer': 'Practice answer',
              'createdAt': DateTime(2026, 1, 2).toIso8601String(),
              'updatedAt': DateTime(2026, 1, 2).toIso8601String(),
            },
          ]),
        },
      );

      await tester.pumpWidget(
        wrap(child: HeartJournalScreen(deps: deps), deps: deps),
      );
      await _settle(tester);

      expect(find.text('Free body'), findsOneWidget);
      expect(find.text('Practice answer'), findsOneWidget);
      expect(find.text('Note body'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilterChip, 'Размышления'));
      await _settle(tester);
      expect(find.text('Free body'), findsOneWidget);
      expect(find.text('Note body'), findsNothing);

      await tester.tap(find.widgetWithText(FilterChip, 'Заметки к материалам'));
      await _settle(tester);
      expect(find.text('Note body'), findsOneWidget);
      expect(find.text('Free body'), findsNothing);

      await tester.tap(find.widgetWithText(FilterChip, 'Все'));
      await _settle(tester);
      expect(find.text('Free body'), findsOneWidget);
      expect(find.text('Note body'), findsOneWidget);
    });

    testWidgets('material note shows only go-to-source action', (tester) async {
      final notes = NotesRepository.inMemory();
      await notes.insertNote(
        LearningNote(
          positionId: 'prayer_step_by_step::lesson_1',
          positionTitle: 'Lesson note',
          text: 'Material text',
          createdAt: DateTime(2026, 1, 1),
        ),
      );
      final deps = await depsFor(notesRepository: notes);

      await tester.pumpWidget(
        wrap(child: HeartJournalScreen(deps: deps), deps: deps),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilterChip, 'Заметки к материалам'));
      await tester.pumpAndSettle();

      expect(find.text('Редактировать'), findsNothing);
      expect(find.text('Перейти к источнику'), findsOneWidget);
    });

    testWidgets('creates edits and deletes free entry from journal', (
      tester,
    ) async {
      final heartJournal = HeartJournalRepository.inMemory();
      final deps = await depsFor(heartJournalRepository: heartJournal);

      await tester.pumpWidget(
        wrap(
          child: HeartJournalScreen(deps: deps),
          deps: deps,
          routes: {
            AppRoutes.heartJournalEntry:
                (_) => HeartJournalEntryScreen(
                  deps: deps,
                  args: const HeartJournalEntryArgs.free(),
                ),
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Создать первую запись'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'My title');
      await tester.enterText(find.byType(TextField).last, 'My answer');
      await tester.tap(find.text('Сохранить'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('My answer'), findsOneWidget);

      await tester.tap(find.text('Редактировать').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Updated answer');
      await tester.tap(find.text('Сохранить'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Updated answer'), findsOneWidget);

      await tester.tap(find.text('Удалить запись').first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Удалить запись').last);
      await tester.pumpAndSettle();
      expect(find.text('Updated answer'), findsNothing);
    });

    testWidgets('opens topic source from topic reflection card', (
      tester,
    ) async {
      final heartJournal = HeartJournalRepository.inMemory();
      await heartJournal.saveTopicReflection(
        topicId: DevelopmentCatalog.goalDevelopPatience,
        sourceTitle: 'Сабр',
        blockId: 'sabr_reflection',
        questionId: 'sabr_reflection::0',
        questionText: 'Topic question',
        answer: 'Topic answer',
        locale: 'ru',
      );
      final deps = await depsFor(heartJournalRepository: heartJournal);
      String? openedRoute;
      Object? openedArgs;

      await tester.pumpWidget(
        wrap(
          child: HeartJournalScreen(deps: deps),
          deps: deps,
          routes: {
            AppRoutes.patiencePath: (ctx) {
              openedRoute = AppRoutes.patiencePath;
              openedArgs = ModalRoute.of(ctx)?.settings.arguments;
              return const Scaffold(body: Text('Topic screen'));
            },
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilterChip, 'Размышления'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Перейти к источнику'));
      await tester.pumpAndSettle();

      expect(openedRoute, AppRoutes.patiencePath);
      expect(openedArgs, DevelopmentCatalog.goalDevelopPatience);
      expect(find.text('Topic screen'), findsOneWidget);
    });

    testWidgets('opens composite and legacy material note sources', (
      tester,
    ) async {
      final notes = NotesRepository.inMemory();
      await notes.insertNote(
        LearningNote(
          positionId: 'prayer_step_by_step::lesson_1',
          positionTitle: 'Composite',
          text: 'Composite note',
          createdAt: DateTime(2026, 1, 1),
        ),
      );
      await notes.insertNote(
        LearningNote(
          positionId: '01-sidq',
          positionTitle: 'Legacy',
          text: 'Legacy note',
          createdAt: DateTime(2026, 1, 2),
        ),
      );

      final deps = await depsFor(notesRepository: notes);
      final navigator = _CapturingResourceNavigator();

      await tester.pumpWidget(
        wrap(
          child: HeartJournalScreen(deps: deps, resourceNavigator: navigator),
          deps: deps,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilterChip, 'Заметки к материалам'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Composite note'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Legacy note'));
      await tester.pumpAndSettle();

      expect(navigator.opened.length, 2);
      expect(navigator.opened[0].resourceId, 'prayer_step_by_step');
      expect(navigator.opened[0].positionId, 'lesson_1');
      expect(navigator.opened[1].resourceId, 'encyclopedia_character');
      expect(navigator.opened[1].positionId, '01-sidq');
    });
  });

  group('Heart journal localization widgets', () {
    for (final locale in [
      const Locale('ru'),
      const Locale('en'),
      const Locale('tg'),
      const Locale('uz'),
    ]) {
      testWidgets(
        'journal and entry screens build for ${locale.languageCode}',
        (tester) async {
          final deps = await depsFor(
          locale: locale,
          loadTopicsCatalog: locale.languageCode == 'en',
        );
          await tester.pumpWidget(
            wrap(
              child: HeartJournalScreen(deps: deps),
              deps: deps,
              locale: locale,
              routes: {
                AppRoutes.heartJournalEntry:
                    (_) => HeartJournalEntryScreen(
                      deps: deps,
                      args: const HeartJournalEntryArgs.free(),
                    ),
              },
            ),
          );
          await tester.pumpAndSettle();

          await AppLocalizations.delegate.load(locale);
          final l10n = lookupAppLocalizations(locale);
          expect(find.text(l10n.homeQuickJournal), findsOneWidget);

          await tester.tap(find.byType(FloatingActionButton));
          await tester.pumpAndSettle();
          expect(find.text(l10n.heartJournalFreeEntryTitle), findsOneWidget);
        },
      );
    }

    testWidgets('user answer text stays unchanged after locale switch', (
      tester,
    ) async {
      final heartJournal = HeartJournalRepository.inMemory();
      await heartJournal.saveFreeEntry(
        answer: 'Мой русский текст',
        locale: 'ru',
        title: 'Мой заголовок',
      );
      final depsRu = await depsFor(
        locale: const Locale('ru'),
        heartJournalRepository: heartJournal,
      );

      await tester.pumpWidget(
        wrap(
          child: HeartJournalScreen(deps: depsRu),
          deps: depsRu,
          locale: const Locale('ru'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Мой русский текст'), findsOneWidget);
      expect(find.text('Мой заголовок'), findsOneWidget);

      final depsEn = await depsFor(
        locale: const Locale('en'),
        heartJournalRepository: heartJournal,
      );
      await tester.pumpWidget(
        wrap(
          child: HeartJournalScreen(deps: depsEn),
          deps: depsEn,
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Мой русский текст'), findsOneWidget);
      expect(find.text('Мой заголовок'), findsOneWidget);
    });
  });
}
