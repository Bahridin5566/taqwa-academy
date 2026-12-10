import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'package:taqwa_academy/shared/data/local_app_database.dart';
import 'package:taqwa_academy/shared/domain/learning_note.dart';

class NotesRepository {
  NotesRepository() : _memoryNotes = null;

  @visibleForTesting
  NotesRepository.inMemory() : _memoryNotes = [], _memoryNextId = 1;

  static const _webNotesKey = 'web_chapter_notes';
  static const _nextWebIdKey = 'web_notes_next_id';

  final List<LearningNote>? _memoryNotes;
  int _memoryNextId = 1;

  Database? _database;

  bool get _usesMemory => _memoryNotes != null;

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await LocalAppDatabase.instance;
    return _database!;
  }

  Future<List<LearningNote>> _getWebNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_webNotesKey);
    if (raw == null || raw.isEmpty) return [];

    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => LearningNote.fromMap(Map<String, Object?>.from(e as Map)))
        .toList();
  }

  Future<void> _saveWebNotes(List<LearningNote> notes) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(notes.map((n) => n.toMap()).toList());
    await prefs.setString(_webNotesKey, encoded);
  }

  Future<int> _nextWebId() async {
    final prefs = await SharedPreferences.getInstance();
    final next = (prefs.getInt(_nextWebIdKey) ?? 1);
    await prefs.setInt(_nextWebIdKey, next + 1);
    return next;
  }

  Future<List<LearningNote>> getAllNotes() async {
    if (_usesMemory) {
      final notes = List<LearningNote>.from(_memoryNotes!);
      notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return notes;
    }

    if (kIsWeb) {
      final notes = await _getWebNotes();
      notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return notes;
    }

    final db = await database;
    final rows = await db.query('chapter_notes', orderBy: 'created_at DESC');
    return rows.map(LearningNote.fromMap).toList();
  }

  Future<List<LearningNote>> getNotesForPosition(String positionId) async {
    if (_usesMemory) {
      return _memoryNotes!
          .where((note) => note.positionId == positionId)
          .toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }

    if (kIsWeb) {
      final notes = await _getWebNotes();
      return notes.where((note) => note.positionId == positionId).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }

    final db = await database;
    final rows = await db.query(
      'chapter_notes',
      where: 'chapter_id = ?',
      whereArgs: [positionId],
      orderBy: 'created_at ASC',
    );
    return rows.map(LearningNote.fromMap).toList();
  }

  Future<LearningNote> insertNote(LearningNote note) async {
    if (_usesMemory) {
      final saved = note.copyWith(id: _memoryNextId++);
      _memoryNotes!.add(saved);
      return saved;
    }

    if (kIsWeb) {
      final notes = await _getWebNotes();
      final saved = note.copyWith(id: await _nextWebId());
      notes.add(saved);
      await _saveWebNotes(notes);
      return saved;
    }

    final db = await database;
    final id = await db.insert('chapter_notes', note.toMap());
    return note.copyWith(id: id);
  }

  Future<void> updateNote(LearningNote note) async {
    if (_usesMemory) {
      final memoryNotes = _memoryNotes!;
      final index = memoryNotes.indexWhere((item) => item.id == note.id);
      if (index >= 0) {
        memoryNotes[index] = note;
      }
      return;
    }

    if (kIsWeb) {
      final notes = await _getWebNotes();
      final index = notes.indexWhere((item) => item.id == note.id);
      if (index >= 0) {
        notes[index] = note;
        await _saveWebNotes(notes);
      }
      return;
    }

    final db = await database;
    await db.update(
      'chapter_notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<void> deleteNote(int id) async {
    if (_usesMemory) {
      _memoryNotes!.removeWhere((note) => note.id == id);
      return;
    }

    if (kIsWeb) {
      final notes = await _getWebNotes();
      notes.removeWhere((note) => note.id == id);
      await _saveWebNotes(notes);
      return;
    }

    final db = await database;
    await db.delete('chapter_notes', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countNotes() async {
    if (_usesMemory) {
      return _memoryNotes!.length;
    }

    if (kIsWeb) {
      return (await _getWebNotes()).length;
    }

    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as c FROM chapter_notes');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
