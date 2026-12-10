import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/core/l10n/fallback_localizations.dart';
import 'package:taqwa_academy/core/l10n/locale_service.dart';
import 'package:taqwa_academy/features/learning/presentation/widgets/note_editor_sheet.dart';
import 'package:taqwa_academy/shared/data/learning_progress_repository.dart';
import 'package:taqwa_academy/shared/data/notes_repository.dart';
import 'package:taqwa_academy/shared/domain/learning_note.dart';
import 'package:taqwa_academy/shared/presentation/widgets/managed_text_field_dialog.dart';

const _testLessonId = '01-sidq';

void main() {
  const resourceId = LearningProgressRepository.legacyResourceId;
  const lessonId = _testLessonId;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
    FlutterError.onError = (details) {
      final message = details.exceptionAsString();
      if (message.contains('google_fonts') ||
          message.contains('Failed to load font')) {
        return;
      }
      FlutterError.presentError(details);
    };
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('NoteEditorSheet lifecycle', () {
    testWidgets('opens, saves text, and closes without assertion', (
      tester,
    ) async {
      String? savedText;

      await tester.pumpWidget(
        _localizedApp(
          Builder(
            builder: (context) {
              return FilledButton(
                onPressed: () async {
                  savedText = await NoteEditorSheet.show(
                    context,
                    title: 'Add note',
                  );
                },
                child: const Text('Open'),
              );
            },
          ),
          locale: const Locale('ru'),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Короткая заметка');
      await tester.tap(find.text('Сохранить'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(savedText, 'Короткая заметка');
      expect(tester.takeException(), isNull);
    });

    testWidgets('dismiss without save returns null', (tester) async {
      String? savedText;

      await tester.pumpWidget(
        _localizedApp(
          Builder(
            builder: (context) {
              return FilledButton(
                onPressed: () async {
                  savedText = await NoteEditorSheet.show(
                    context,
                    title: 'Add note',
                  );
                },
                child: const Text('Open'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      expect(savedText, isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty note is rejected by validator', (tester) async {
      String? savedText;

      await tester.pumpWidget(
        _localizedApp(
          Builder(
            builder: (context) {
              return FilledButton(
                onPressed: () async {
                  savedText = await NoteEditorSheet.show(
                    context,
                    title: 'Add note',
                  );
                },
                child: const Text('Open'),
              );
            },
          ),
          locale: const Locale('en'),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pump();

      expect(savedText, isNull);
      expect(find.byType(NoteEditorSheet), findsOneWidget);
    });

    testWidgets('double save tap closes editor once', (tester) async {
      await tester.pumpWidget(
        _localizedApp(
          Builder(
            builder: (context) {
              return FilledButton(
                onPressed: () {
                  NoteEditorSheet.show(context, title: 'Add note');
                },
                child: const Text('Open'),
              );
            },
          ),
          locale: const Locale('en'),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Note text');
      await tester.tap(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.byType(NoteEditorSheet), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('long note text is accepted', (tester) async {
      final longText = List.filled(40, 'Заметка').join(' ');
      String? savedText;

      await tester.pumpWidget(
        _localizedApp(
          Builder(
            builder: (context) {
              return FilledButton(
                onPressed: () async {
                  savedText = await NoteEditorSheet.show(
                    context,
                    title: 'Добавить заметку',
                  );
                },
                child: const Text('Open'),
              );
            },
          ),
          locale: const Locale('ru'),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(find.byType(TextField), longText);
      await tester.tap(find.text('Сохранить'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(savedText, longText.trim());
    });
  });

  group('ManagedTextFieldDialog lifecycle', () {
    testWidgets('returns edited text and disposes controller safely', (
      tester,
    ) async {
      String? savedText;

      await tester.pumpWidget(
        _localizedApp(
          Builder(
            builder: (context) {
              return FilledButton(
                onPressed: () async {
                  savedText = await ManagedTextFieldDialog.show(
                    context,
                    title: 'Edit',
                    cancelLabel: 'Cancel',
                    saveLabel: 'Save',
                    initialText: 'Old',
                  );
                },
                child: const Text('Open dialog'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Updated reflection');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(savedText, 'Updated reflection');
      expect(tester.takeException(), isNull);
    });
  });

  group('book chapter note scenario (production flow)', () {
    Future<void> pumpHost(
      WidgetTester tester, {
      required NotesRepository notesRepository,
      Locale locale = const Locale('ru'),
    }) async {
      await tester.pumpWidget(
        _localizedApp(
          ChapterNoteScenarioHost(notesRepository: notesRepository),
          locale: locale,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
    }

    Future<void> settle(WidgetTester tester, {int frames = 5}) async {
      for (var i = 0; i < frames; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets('add note full scenario saves and displays note', (
      tester,
    ) async {
      final notesRepository = NotesRepository.inMemory();
      await pumpHost(tester, notesRepository: notesRepository);

      await tester.tap(find.byKey(const Key('chapter-add-note')));
      await settle(tester, frames: 8);
      await tester.enterText(find.byType(TextField), 'Заметка из теста');
      await tester.tap(find.text('Сохранить'));
      await settle(tester, frames: 10);

      expect(await notesRepository.countNotes(), 1);
      expect(find.textContaining('Заметка из теста'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('edit and delete note', (tester) async {
      final notesRepository = NotesRepository.inMemory();
      await notesRepository.insertNote(
        LearningNote(
          positionId: lessonId,
          positionTitle: 'Chapter',
          text: 'Initial note',
          createdAt: DateTime.now(),
        ),
      );

      await pumpHost(tester, notesRepository: notesRepository);
      expect(find.textContaining('Initial note'), findsOneWidget);

      await tester.tap(find.byKey(const Key('chapter-edit-note-1')));
      await settle(tester, frames: 8);
      await tester.enterText(find.byType(TextField), 'Edited note');
      await tester.tap(find.text('Сохранить'));
      await settle(tester, frames: 10);

      expect(find.textContaining('Edited note'), findsOneWidget);

      await tester.tap(find.byKey(const Key('chapter-delete-note-1')));
      await settle(tester, frames: 8);
      await tester.tap(find.text('Удалить').last);
      await settle(tester, frames: 8);

      expect(find.textContaining('Edited note'), findsNothing);
      expect(await notesRepository.countNotes(), 0);
    });

    testWidgets('repository failure keeps editor open and shows message', (
      tester,
    ) async {
      final notesRepository = _FailingNotesRepository();
      await pumpHost(tester, notesRepository: notesRepository);

      await tester.tap(find.byKey(const Key('chapter-add-note')));
      await settle(tester, frames: 8);
      await tester.enterText(find.byType(TextField), 'Should fail');
      await tester.tap(find.text('Сохранить'));
      await settle(tester, frames: 10);

      expect(
        find.text('Не удалось сохранить заметку. Попробуйте ещё раз.'),
        findsOneWidget,
      );
      expect(find.byType(NoteEditorSheet), findsOneWidget);
      expect(find.text('Should fail'), findsOneWidget);
      expect(await notesRepository.countNotes(), 0);
    });

    testWidgets('book progress is unchanged after adding note', (tester) async {
      final notesRepository = NotesRepository.inMemory();
      final progressRepository = LearningProgressRepository();
      final before = await progressRepository.getProgress(resourceId);
      final completedBefore = before.completedLessonIds.length;

      await pumpHost(tester, notesRepository: notesRepository);
      await tester.tap(find.byKey(const Key('chapter-add-note')));
      await settle(tester, frames: 8);
      await tester.enterText(find.byType(TextField), 'Progress check');
      await tester.tap(find.text('Сохранить'));
      await settle(tester, frames: 10);

      final after = await progressRepository.getProgress(resourceId);
      expect(after.completedLessonIds.length, completedBefore);
    });

    testWidgets('add note works in tg locale', (tester) async {
      final notesRepository = NotesRepository.inMemory();
      await pumpHost(
        tester,
        notesRepository: notesRepository,
        locale: const Locale('tg'),
      );
      await tester.tap(find.byKey(const Key('chapter-add-note')));
      await settle(tester, frames: 8);
      await tester.enterText(find.byType(TextField), 'Locale tg');
      await tester.tap(find.text('Сабт кунед'));
      await settle(tester, frames: 10);
      expect(await notesRepository.countNotes(), 1);
    });

    testWidgets('add note works in uz locale', (tester) async {
      final notesRepository = NotesRepository.inMemory();
      await pumpHost(
        tester,
        notesRepository: notesRepository,
        locale: const Locale('uz'),
      );
      await tester.tap(find.byKey(const Key('chapter-add-note')));
      await settle(tester, frames: 8);
      await tester.enterText(find.byType(TextField), 'Locale uz');
      await tester.tap(find.text('Saqlash'));
      await settle(tester, frames: 10);
      expect(await notesRepository.countNotes(), 1);
    });
  });

  test('learning content screen uses NoteEditorSheet lifecycle', () {
    final source =
        File(
          'lib/features/learning/presentation/screens/learning_content_screen.dart',
        ).readAsStringSync();
    expect(source.contains('NoteEditorSheet.show'), isTrue);
    expect(source.contains('controller.dispose();'), isFalse);
    expect(source.contains('TextEditingController();'), isFalse);
  });

  test('in-memory notes repository preserves note ids on insert', () async {
    final repository = NotesRepository.inMemory();
    final saved = await repository.insertNote(
      LearningNote(
        positionId: lessonId,
        positionTitle: 'Chapter',
        text: 'One',
        createdAt: DateTime(2026, 1, 1),
      ),
    );

    expect(saved.id, 1);
    final notes = await repository.getNotesForPosition(lessonId);
    expect(notes.single.text, 'One');
    expect(notes.single.id, 1);
  });
}

class _FailingNotesRepository extends NotesRepository {
  _FailingNotesRepository() : super.inMemory();

  @override
  Future<LearningNote> insertNote(LearningNote note) async {
    throw StateError('save failed');
  }
}

Widget _localizedApp(Widget home, {Locale locale = const Locale('en')}) {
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
    home: home,
  );
}

/// Host widget that mirrors the fixed note flow from [LearningContentScreen].
class ChapterNoteScenarioHost extends StatefulWidget {
  const ChapterNoteScenarioHost({
    super.key,
    required this.notesRepository,
    this.chapterTitle = 'Сидқ',
    this.positionId = _testLessonId,
  });

  final NotesRepository notesRepository;
  final String chapterTitle;
  final String positionId;

  @override
  State<ChapterNoteScenarioHost> createState() =>
      _ChapterNoteScenarioHostState();
}

class _ChapterNoteScenarioHostState extends State<ChapterNoteScenarioHost> {
  List<LearningNote> _notes = [];

  @override
  void initState() {
    super.initState();
    _refreshNotes();
  }

  Future<void> _refreshNotes() async {
    final notes = await widget.notesRepository.getNotesForPosition(
      widget.positionId,
    );
    if (!mounted) return;
    setState(() => _notes = notes);
  }

  Future<void> _addNote() async {
    final l10n = AppLocalizations.of(context)!;
    final text = await NoteEditorSheet.show(
      context,
      title: '${l10n.addNote} — ${widget.chapterTitle}',
      onSave: (value) async {
        await widget.notesRepository.insertNote(
          LearningNote(
            positionId: widget.positionId,
            positionTitle: widget.chapterTitle,
            text: value,
            createdAt: DateTime.now(),
          ),
        );
      },
    );
    if (!mounted || text == null) return;
    await _refreshNotes();
  }

  Future<void> _editNote(LearningNote note) async {
    final l10n = AppLocalizations.of(context)!;
    final text = await NoteEditorSheet.show(
      context,
      title: '${l10n.editNote} — ${note.positionTitle}',
      initialText: note.text,
      onSave: (value) async {
        await widget.notesRepository.updateNote(
          note.copyWith(text: value, updatedAt: DateTime.now()),
        );
      },
    );
    if (!mounted || text == null) return;
    await _refreshNotes();
  }

  Future<void> _deleteNote(LearningNote note) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(l10n.deleteNote),
            content: Text(l10n.deleteReflectionMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.deleteNote),
              ),
            ],
          ),
    );
    if (!mounted || confirmed != true || note.id == null) return;
    await widget.notesRepository.deleteNote(note.id!);
    await _refreshNotes();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilledButton(
            key: const Key('chapter-add-note'),
            onPressed: _addNote,
            child: Text(l10n.addNote),
          ),
          const SizedBox(height: 16),
          ..._notes.map(
            (note) => ListTile(
              title: Text('• ${note.text}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    key: Key('chapter-edit-note-${note.id}'),
                    onPressed: () => _editNote(note),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    key: Key('chapter-delete-note-${note.id}'),
                    onPressed: () => _deleteNote(note),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
