import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:taqwa_academy/features/development/data/development_catalog.dart';
import 'package:taqwa_academy/features/development/data/self_reflection_repository.dart';
import 'package:taqwa_academy/features/development/data/topics_catalog_service.dart';
import 'package:taqwa_academy/features/development/domain/self_reflection_entry.dart';
import 'package:taqwa_academy/features/journal/data/heart_journal_repository.dart';
import 'package:taqwa_academy/features/journal/domain/heart_journal_entry.dart';
import 'package:taqwa_academy/features/journal/domain/learning_position_ref.dart';
import 'package:taqwa_academy/shared/data/local_app_database.dart';
import 'package:taqwa_academy/shared/data/notes_repository.dart';
import 'package:taqwa_academy/shared/domain/learning_note.dart';

import 'support/heart_journal_test_helpers.dart';

SelfReflectionEntry _sampleReflection({String id = '1'}) {
  final now = DateTime(2026, 3, 10, 12);
  return SelfReflectionEntry(
    id: id,
    date: now,
    goalId: DevelopmentCatalog.goalDevelopPatience,
    promptId: 'patience_daily_day1',
    answer: 'Мой личный ответ без перевода',
    createdAt: now,
    updatedAt: now,
  );
}

Future<Directory> _tempDbDir() async {
  return Directory.systemTemp.createTemp('heart_journal_sqlite_');
}

bool _isOwnedTempDbDirectory(Directory directory) {
  final tempRoot = p.normalize(Directory.systemTemp.path);
  final parent = p.normalize(directory.parent.path);
  if (parent != tempRoot) return false;
  return p.basename(directory.path).startsWith('heart_journal_sqlite_');
}

Future<void> _cleanupTempDbDirectory(Directory directory) async {
  if (!_isOwnedTempDbDirectory(directory)) return;
  await LocalAppDatabase.resetForTesting();
  if (await directory.exists()) {
    await directory.delete(recursive: true);
  }
}

void _registerTempDbDirectoryCleanup(Directory directory) {
  addTearDown(() async {
    await _cleanupTempDbDirectory(directory);
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  tearDown(() async {
    await LocalAppDatabase.resetForTesting();
  });

  group('regression: development reflection id collision', () {
    test(
      'free and topic entries never replace SharedPreferences reflection id=1',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final reflection = _sampleReflection();
        await prefs.setString(
          'development_self_reflections',
          jsonEncode([reflection.toJson()]),
        );

        final dir = await _tempDbDir();
        _registerTempDbDirectoryCleanup(dir);
        LocalAppDatabase.databasePathOverride = '${dir.path}/collision.db';

        var selfReflection = SelfReflectionRepository(prefs);
        var heartJournal = HeartJournalRepository(prefs: prefs);
        var service = buildHeartJournalService(
          prefs: prefs,
          heartJournalRepository: heartJournal,
          selfReflectionRepository: selfReflection,
        );

        Future<void> expectAllPresent() async {
          final items = await service.loadItems(
            filter: HeartJournalFilter.reflections,
          );
          final dev = items.where(
            (item) =>
                item.kind == HeartJournalListItemKind.developmentReflection,
          );
          final free = items.where(
            (item) => item.kind == HeartJournalListItemKind.freeEntry,
          );
          final topic = items.where(
            (item) => item.kind == HeartJournalListItemKind.topicReflection,
          );

          expect(dev.length, 1);
          expect(dev.single.developmentReflection!.id, '1');
          expect(dev.single.developmentReflection!.answer, reflection.answer);
          expect(free.length, 1);
          expect(free.single.storedEntry!.answer, 'Свободная запись');
          expect(topic.length, 1);
          expect(topic.single.storedEntry!.answer, 'Ответ по теме');
        }

        var items = await service.loadItems(
          filter: HeartJournalFilter.reflections,
        );
        expect(items.length, 1);
        expect(items.single.developmentReflection!.id, '1');

        await heartJournal.saveFreeEntry(
          answer: 'Свободная запись',
          locale: 'ru',
        );

        for (var i = 0; i < 3; i++) {
          await service.loadItems(filter: HeartJournalFilter.reflections);
        }

        await heartJournal.saveTopicReflection(
          topicId: DevelopmentCatalog.goalDevelopPatience,
          sourceTitle: 'Сабр',
          blockId: 'sabr_reflection',
          questionId: 'sabr_reflection::0',
          questionText: 'Вопрос?',
          answer: 'Ответ по теме',
          locale: 'ru',
        );

        await expectAllPresent();

        selfReflection = SelfReflectionRepository(prefs);
        heartJournal = HeartJournalRepository(prefs: prefs);
        service = buildHeartJournalService(
          prefs: prefs,
          heartJournalRepository: heartJournal,
          selfReflectionRepository: selfReflection,
        );

        await expectAllPresent();

        final stored = await heartJournal.getAllStored();
        expect(
          stored.every(
            (entry) =>
                entry.entryType != HeartJournalEntryType.developmentReflection,
          ),
          isTrue,
        );
        expect(stored.every((entry) => entry.id != '1'), isTrue);
        expect(
          prefs.getString('development_self_reflections'),
          contains('"id":"1"'),
        );
      },
    );
  });

  group('Heart journal aggregation', () {
    test('shows development reflections only from SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final selfReflection = SelfReflectionRepository(prefs);
      await selfReflection.save(
        goalId: DevelopmentCatalog.goalDevelopPatience,
        promptId: 'patience_daily_day1',
        answer: 'Старый ответ',
      );

      final service = buildHeartJournalService(
        prefs: prefs,
        selfReflectionRepository: selfReflection,
      );
      final items = await service.loadItems(
        filter: HeartJournalFilter.reflections,
      );

      expect(items.length, 1);
      expect(items.single.kind, HeartJournalListItemKind.developmentReflection);
      expect(items.single.developmentReflection!.answer, 'Старый ответ');
    });

    test('aggregates book notes without copying them', () async {
      final notes = NotesRepository.inMemory();
      final inserted = await notes.insertNote(
        LearningNote(
          positionId: 'prayer_step_by_step::lesson_1',
          positionTitle: 'Saved chapter title',
          text: 'Book note text',
          createdAt: DateTime(2026, 4, 1),
        ),
      );

      final service = buildHeartJournalService(notesRepository: notes);
      final items = await service.loadItems(
        filter: HeartJournalFilter.materialNotes,
      );

      expect(items.length, 1);
      expect(items.single.kind, HeartJournalListItemKind.materialNote);
      expect(items.single.materialNote!.id, inserted.id);
    });
  });

  group('Heart journal topic reflections', () {
    test('uses namespaced topic ids', () async {
      final heartJournal = HeartJournalRepository.inMemory();
      final saved = await heartJournal.saveTopicReflection(
        topicId: DevelopmentCatalog.goalDevelopPatience,
        sourceTitle: 'Сабр',
        blockId: 'sabr_reflection',
        questionId: 'sabr_reflection::0',
        questionText: 'Вопрос?',
        answer: 'Ответ',
        locale: 'ru',
      );

      expect(saved.id.startsWith('topic:'), isTrue);
    });

    test('resolveTopicTitle uses current locale with saved fallback', () async {
      final catalogRu = TopicsCatalogService(locale: const Locale('ru'));
      await catalogRu.ensureLoaded();
      final serviceRu = buildHeartJournalService(
        topicsCatalogService: catalogRu,
      );

      expect(
        serviceRu.resolveTopicTitle(
          topicId: DevelopmentCatalog.goalDevelopPatience,
          savedTitle: 'Fallback title',
        ),
        'Сабр',
      );
    });
  });

  group('Heart journal CRUD', () {
    test('creates free entry with namespaced id', () async {
      final heartJournal = HeartJournalRepository.inMemory();
      final created = await heartJournal.saveFreeEntry(
        answer: 'First thoughts',
        locale: 'en',
        title: 'Morning note',
      );

      expect(created.id.startsWith('free:'), isTrue);
      expect(created.answer, 'First thoughts');
    });

    test('clears free entry title explicitly', () async {
      final heartJournal = HeartJournalRepository.inMemory();
      final created = await heartJournal.saveFreeEntry(
        answer: 'Body',
        locale: 'ru',
        title: 'Заголовок',
      );

      final updated = await heartJournal.saveFreeEntry(
        answer: 'Body',
        locale: 'ru',
        title: null,
        existingId: created.id,
      );

      expect(updated.title, isNull);

      final reloaded = await heartJournal.getById(created.id);
      expect(reloaded!.title, isNull);
    });

    test('edits legacy numeric free entry id', () async {
      final heartJournal = HeartJournalRepository.inMemory();
      await heartJournal.insertStoredForTesting(
        HeartJournalStoredEntry(
          id: '7',
          entryType: HeartJournalEntryType.free,
          answer: 'Legacy',
          createdAt: DateTime(2026, 1, 1),
          updatedAt: DateTime(2026, 1, 1),
          locale: 'ru',
          title: 'Old title',
        ),
      );

      final updated = await heartJournal.saveFreeEntry(
        answer: 'Legacy updated',
        locale: 'ru',
        title: null,
        existingId: '7',
      );

      expect(updated.id, '7');
      expect(updated.answer, 'Legacy updated');
      expect(updated.title, isNull);
    });
  });

  group('SQLite migration', () {
    test(
      'v1 to v3 preserves chapter_notes and adds heart journal schema',
      () async {
        final dir = await _tempDbDir();
        _registerTempDbDirectoryCleanup(dir);
        final path = '${dir.path}/v1.db';

        final v1 = await openDatabase(
          path,
          version: 1,
          onCreate: (db, version) async {
            await LocalAppDatabase.createChapterNotesTable(db);
          },
        );
        await v1.insert('chapter_notes', {
          'chapter_id': '01-sidq',
          'chapter_title': 'Chapter',
          'text': 'Note text',
          'created_at': DateTime(2026, 2, 1).toIso8601String(),
        });
        await v1.close();

        LocalAppDatabase.databasePathOverride = path;
        final upgraded = await LocalAppDatabase.instance;

        final notes = await upgraded.query('chapter_notes');
        expect(notes.length, 1);
        expect(notes.single['text'], 'Note text');

        final journalTables = await upgraded.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table' AND name='heart_journal_entries'",
        );
        expect(journalTables.length, 1);

        final indexes = await upgraded.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='index' AND name LIKE 'idx_heart_journal_%'",
        );
        expect(indexes.length, greaterThanOrEqualTo(2));
      },
    );

    test(
      'v2 to v3 removes duplicated developmentReflection rows only',
      () async {
        final dir = await _tempDbDir();
        _registerTempDbDirectoryCleanup(dir);
        final path = '${dir.path}/v2.db';
        final now = DateTime(2026, 5, 1).toIso8601String();

        final v2 = await openDatabase(
          path,
          version: 2,
          onCreate: (db, version) async {
            await LocalAppDatabase.createChapterNotesTable(db);
            await LocalAppDatabase.createHeartJournalEntriesTable(db);
          },
        );
        await v2.insert('chapter_notes', {
          'chapter_id': 'prayer_step_by_step::lesson_1',
          'chapter_title': 'Lesson',
          'text': 'Saved note',
          'created_at': now,
        });
        await v2.insert('heart_journal_entries', {
          'id': '1',
          'entry_type': HeartJournalEntryType.developmentReflection.name,
          'answer': 'duplicate',
          'created_at': now,
          'updated_at': now,
          'locale': 'unknown',
        });
        await v2.insert('heart_journal_entries', {
          'id': '2',
          'entry_type': HeartJournalEntryType.free.name,
          'answer': 'free answer',
          'created_at': now,
          'updated_at': now,
          'locale': 'ru',
        });
        await v2.insert('heart_journal_entries', {
          'id': '3',
          'entry_type': HeartJournalEntryType.topicReflection.name,
          'answer': 'topic answer',
          'created_at': now,
          'updated_at': now,
          'locale': 'ru',
          'topic_id': DevelopmentCatalog.goalDevelopPatience,
          'question_id': 'q1',
        });
        await v2.close();

        LocalAppDatabase.databasePathOverride = path;
        final upgraded = await LocalAppDatabase.instance;

        final notes = await upgraded.query('chapter_notes');
        expect(notes.single['text'], 'Saved note');

        final journal = await upgraded.query('heart_journal_entries');
        expect(journal.length, 2);
        expect(
          journal.every(
            (row) =>
                row['entry_type'] !=
                HeartJournalEntryType.developmentReflection.name,
          ),
          isTrue,
        );
        expect(journal.map((row) => row['id']).toSet(), {'2', '3'});

        await LocalAppDatabase.resetForTesting();
        LocalAppDatabase.databasePathOverride = path;
        final reopened = await LocalAppDatabase.instance;
        final again = await reopened.query('heart_journal_entries');
        expect(again.length, 2);
      },
    );
  });

  group('Heart journal localization keys', () {
    test('all heart journal keys exist in four ARB files', () {
      for (final locale in ['ru', 'en', 'tg', 'uz']) {
        final raw = File('lib/l10n/app_$locale.arb').readAsStringSync();
        final json = jsonDecode(raw) as Map<String, dynamic>;
        for (final key in heartJournalLocalizationKeys) {
          expect(json.containsKey(key), isTrue, reason: '$locale missing $key');
          expect(json[key], isNotEmpty, reason: '$locale empty $key');
        }
      }
    });
  });

  group('LearningPositionRef', () {
    test('parses composite and legacy position ids', () {
      final composite = LearningPositionRef.fromPositionId(
        'prayer_step_by_step::lesson_1',
      );
      expect(composite.resourceId, 'prayer_step_by_step');
      expect(composite.lessonId, 'lesson_1');

      final legacy = LearningPositionRef.fromPositionId('01-sidq');
      expect(legacy.resourceId, 'encyclopedia_character');
      expect(legacy.lessonId, '01-sidq');
    });
  });
}
