import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Shared SQLite database for local user content (chapter notes, heart journal).
class LocalAppDatabase {
  LocalAppDatabase._();

  static const currentVersion = 3;
  static const _dbName = 'ahloqi_islami.db';
  static const developmentReflectionType = 'developmentReflection';

  static Database? _database;

  /// When set, [instance] opens this exact file path (used in migration tests).
  @visibleForTesting
  static String? databasePathOverride;

  static Future<Database> get instance async {
    if (_database != null) return _database!;
    final basePath = await getDatabasesPath();
    final path = databasePathOverride ?? p.join(basePath, _dbName);
    _database = await openDatabase(
      path,
      version: currentVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    return _database!;
  }

  @visibleForTesting
  static Future<void> resetForTesting() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
    databasePathOverride = null;
  }

  static Future<void> _onCreate(Database db, int version) async {
    await createChapterNotesTable(db);
    await createHeartJournalEntriesTable(db);
  }

  static Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await createHeartJournalEntriesTable(db);
    }
    if (oldVersion < 3) {
      await purgeDevelopmentReflectionEntries(db);
    }
  }

  static Future<void> createChapterNotesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS chapter_notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        chapter_id TEXT NOT NULL,
        chapter_title TEXT NOT NULL,
        text TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        block_index INTEGER
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_notes_chapter ON chapter_notes(chapter_id)',
    );
  }

  static Future<void> createHeartJournalEntriesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS heart_journal_entries (
        id TEXT PRIMARY KEY,
        entry_type TEXT NOT NULL,
        answer TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        locale TEXT NOT NULL,
        reflection_date TEXT,
        goal_id TEXT,
        practice_id TEXT,
        prompt_id TEXT,
        topic_id TEXT,
        source_title TEXT,
        block_id TEXT,
        question_id TEXT,
        question_text TEXT,
        title TEXT
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_heart_journal_type ON heart_journal_entries(entry_type)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_heart_journal_topic ON heart_journal_entries(topic_id, question_id)',
    );
  }

  static Future<void> purgeDevelopmentReflectionEntries(Database db) async {
    await db.delete(
      'heart_journal_entries',
      where: 'entry_type = ?',
      whereArgs: [developmentReflectionType],
    );
  }
}
