import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/features/development/domain/self_reflection_entry.dart';
import 'package:taqwa_academy/features/journal/domain/heart_journal_entry.dart';
import 'package:taqwa_academy/shared/data/local_app_database.dart';
import 'package:taqwa_academy/shared/domain/learning_note.dart';

class HeartJournalListItem {
  const HeartJournalListItem({
    required this.kind,
    required this.sortDate,
    this.developmentReflection,
    this.materialNote,
    this.storedEntry,
  }) : assert(
         (kind == HeartJournalListItemKind.developmentReflection &&
                 developmentReflection != null) ||
             (kind == HeartJournalListItemKind.materialNote &&
                 materialNote != null) ||
             ((kind == HeartJournalListItemKind.topicReflection ||
                     kind == HeartJournalListItemKind.freeEntry) &&
                 storedEntry != null),
       );

  final HeartJournalListItemKind kind;
  final DateTime sortDate;
  final SelfReflectionEntry? developmentReflection;
  final LearningNote? materialNote;
  final HeartJournalStoredEntry? storedEntry;

  String get id => switch (kind) {
    HeartJournalListItemKind.developmentReflection =>
      'reflection:${developmentReflection!.id}',
    HeartJournalListItemKind.materialNote => 'note:${materialNote!.id}',
    HeartJournalListItemKind.topicReflection => 'stored:${storedEntry!.id}',
    HeartJournalListItemKind.freeEntry => 'stored:${storedEntry!.id}',
  };
}

class HeartJournalRepository {
  HeartJournalRepository({SharedPreferences? prefs})
    : _prefs = prefs,
      _memoryEntries = null;

  @visibleForTesting
  HeartJournalRepository.inMemory() : _prefs = null, _memoryEntries = [];

  static const _webEntriesKey = 'web_heart_journal_entries';

  final SharedPreferences? _prefs;
  final List<HeartJournalStoredEntry>? _memoryEntries;

  bool get _usesMemory => _memoryEntries != null;

  Future<List<HeartJournalStoredEntry>> getAllStored() async {
    final entries = await _loadStoredEntries();
    entries.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return entries;
  }

  Future<HeartJournalStoredEntry?> getById(String id) async {
    if (_usesMemory) {
      for (final entry in _memoryEntries!) {
        if (entry.id == id) return entry;
      }
      return null;
    }

    if (kIsWeb) {
      final entries = await _loadWebEntries();
      for (final entry in entries) {
        if (entry.id == id) return entry;
      }
      return null;
    }

    final db = await LocalAppDatabase.instance;
    final rows = await db.query(
      'heart_journal_entries',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return HeartJournalStoredEntry.fromMap(rows.first);
  }

  Future<HeartJournalStoredEntry?> topicEntry({
    required String topicId,
    required String questionId,
  }) async {
    final entries = await _loadStoredEntries();
    for (final entry in entries) {
      if (entry.entryType == HeartJournalEntryType.topicReflection &&
          entry.topicId == topicId &&
          entry.questionId == questionId) {
        return entry;
      }
    }
    return null;
  }

  Future<HeartJournalStoredEntry> saveTopicReflection({
    required String topicId,
    required String sourceTitle,
    required String blockId,
    required String questionId,
    required String questionText,
    required String answer,
    required String locale,
    String? existingId,
  }) async {
    final now = DateTime.now();
    if (existingId != null) {
      final existing = await getById(existingId);
      if (existing != null &&
          existing.entryType == HeartJournalEntryType.topicReflection) {
        return _updateStored(existing.copyWith(answer: answer, updatedAt: now));
      }
    }

    final duplicate = await topicEntry(
      topicId: topicId,
      questionId: questionId,
    );
    if (duplicate != null) {
      return _updateStored(duplicate.copyWith(answer: answer, updatedAt: now));
    }

    return _insertStored(
      HeartJournalStoredEntry(
        id: _newNamespacedId('topic'),
        entryType: HeartJournalEntryType.topicReflection,
        answer: answer,
        createdAt: now,
        updatedAt: now,
        locale: locale,
        topicId: topicId,
        sourceTitle: sourceTitle,
        blockId: blockId,
        questionId: questionId,
        questionText: questionText,
      ),
    );
  }

  Future<HeartJournalStoredEntry> saveFreeEntry({
    required String answer,
    required String locale,
    String? title,
    String? existingId,
  }) async {
    final now = DateTime.now();
    if (existingId != null) {
      final existing = await getById(existingId);
      if (existing != null &&
          existing.entryType == HeartJournalEntryType.free) {
        return _updateStored(
          existing.copyWith(
            answer: answer,
            updatedAt: now,
            title: title,
            replaceTitle: true,
          ),
        );
      }
    }

    return _insertStored(
      HeartJournalStoredEntry(
        id: _newNamespacedId('free'),
        entryType: HeartJournalEntryType.free,
        answer: answer,
        createdAt: now,
        updatedAt: now,
        locale: locale,
        title: title,
      ),
    );
  }

  Future<void> deleteStored(String id) async {
    if (_usesMemory) {
      _memoryEntries!.removeWhere((entry) => entry.id == id);
      return;
    }

    if (kIsWeb) {
      final entries = await _loadWebEntries();
      entries.removeWhere((entry) => entry.id == id);
      await _saveWebEntries(entries);
      return;
    }

    final db = await LocalAppDatabase.instance;
    await db.delete('heart_journal_entries', where: 'id = ?', whereArgs: [id]);
  }

  @visibleForTesting
  Future<HeartJournalStoredEntry> insertStoredForTesting(
    HeartJournalStoredEntry entry,
  ) => _insertStored(entry);

  Future<HeartJournalStoredEntry> _insertStored(
    HeartJournalStoredEntry entry,
  ) async {
    assert(
      entry.entryType == HeartJournalEntryType.free ||
          entry.entryType == HeartJournalEntryType.topicReflection,
    );

    if (_usesMemory) {
      _memoryEntries!.add(entry);
      return entry;
    }

    if (kIsWeb) {
      final entries = await _loadWebEntries();
      entries.add(entry);
      await _saveWebEntries(entries);
      return entry;
    }

    final db = await LocalAppDatabase.instance;
    await db.insert('heart_journal_entries', entry.toMap());
    return entry;
  }

  Future<HeartJournalStoredEntry> _updateStored(
    HeartJournalStoredEntry entry,
  ) async {
    if (_usesMemory) {
      final index = _memoryEntries!.indexWhere((item) => item.id == entry.id);
      if (index < 0) {
        throw StateError('Heart journal entry not found: ${entry.id}');
      }
      _memoryEntries[index] = entry;
      return entry;
    }

    if (kIsWeb) {
      final entries = await _loadWebEntries();
      final index = entries.indexWhere((item) => item.id == entry.id);
      if (index < 0) {
        throw StateError('Heart journal entry not found: ${entry.id}');
      }
      entries[index] = entry;
      await _saveWebEntries(entries);
      return entry;
    }

    final db = await LocalAppDatabase.instance;
    final updated = await db.update(
      'heart_journal_entries',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
    if (updated == 0) {
      throw StateError('Heart journal entry not found: ${entry.id}');
    }
    return entry;
  }

  Future<List<HeartJournalStoredEntry>> _loadStoredEntries() async {
    if (_usesMemory) {
      return List<HeartJournalStoredEntry>.from(_memoryEntries!);
    }

    if (kIsWeb) {
      return _loadWebEntries();
    }

    final db = await LocalAppDatabase.instance;
    final rows = await db.query('heart_journal_entries');
    return rows
        .map(HeartJournalStoredEntry.fromMap)
        .where(
          (entry) =>
              entry.entryType != HeartJournalEntryType.developmentReflection,
        )
        .toList();
  }

  Future<List<HeartJournalStoredEntry>> _loadWebEntries() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final raw = prefs.getString(_webEntriesKey);
    if (raw == null || raw.isEmpty) return [];

    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map(
          (item) => HeartJournalStoredEntry.fromMap(
            Map<String, Object?>.from(item as Map),
          ),
        )
        .where(
          (entry) =>
              entry.entryType != HeartJournalEntryType.developmentReflection,
        )
        .toList();
  }

  Future<void> _saveWebEntries(List<HeartJournalStoredEntry> entries) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(
      _webEntriesKey,
      jsonEncode(entries.map((entry) => entry.toMap()).toList()),
    );
  }

  String _newNamespacedId(String prefix) {
    final random = Random.secure();
    final suffix =
        List<int>.generate(
          16,
          (_) => random.nextInt(256),
        ).map((value) => value.toRadixString(16).padLeft(2, '0')).join();
    return '$prefix:$suffix';
  }
}
