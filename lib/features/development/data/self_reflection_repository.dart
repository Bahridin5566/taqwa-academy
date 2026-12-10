import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/features/development/data/development_catalog.dart';
import 'package:taqwa_academy/features/development/domain/development_practice.dart';
import 'package:taqwa_academy/features/development/domain/self_reflection_entry.dart';

class SelfReflectionRepository {
  SelfReflectionRepository(this._prefs);

  static const _entriesKey = 'development_self_reflections';
  static const _nextIdKey = 'development_reflection_next_id';

  final SharedPreferences _prefs;

  List<SelfReflectionEntry> getAll() {
    final raw = _prefs.getString(_entriesKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => SelfReflectionEntry.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  List<SelfReflectionEntry> forGoal(String goalId) =>
      getAll().where((e) => e.goalId == goalId).toList();

  SelfReflectionEntry? byPrompt(String goalId, String promptId) {
    for (final entry in forGoal(goalId)) {
      if (entry.promptId == promptId) return entry;
    }
    return null;
  }

  Future<SelfReflectionEntry> save({
    required String goalId,
    required String promptId,
    required String answer,
    String? practiceId,
    String? existingId,
  }) async {
    final now = DateTime.now();
    final entries = getAll();

    if (existingId != null) {
      final index = entries.indexWhere((e) => e.id == existingId);
      if (index >= 0) {
        final updated = entries[index].copyWith(answer: answer, updatedAt: now);
        entries[index] = updated;
        await _persist(entries);
        return updated;
      }
    }

    final existing = entries.where(
      (e) => e.goalId == goalId && e.promptId == promptId,
    );
    if (existing.isNotEmpty) {
      final entry = existing.first;
      final updated = entry.copyWith(answer: answer, updatedAt: now);
      final index = entries.indexWhere((e) => e.id == entry.id);
      entries[index] = updated;
      await _persist(entries);
      return updated;
    }

    final id = (await _nextId()).toString();
    final entry = SelfReflectionEntry(
      id: id,
      date: now,
      goalId: goalId,
      practiceId: practiceId,
      promptId: promptId,
      answer: answer,
      createdAt: now,
      updatedAt: now,
    );
    entries.add(entry);
    await _persist(entries);
    return entry;
  }

  Future<void> delete(String id) async {
    final entries = getAll()..removeWhere((e) => e.id == id);
    await _persist(entries);
  }

  Future<void> _persist(List<SelfReflectionEntry> entries) async {
    await _prefs.setString(
      _entriesKey,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }

  Future<int> _nextId() async {
    final next = (_prefs.getInt(_nextIdKey) ?? 1);
    await _prefs.setInt(_nextIdKey, next + 1);
    return next;
  }
}

class DevelopmentPracticeRepository {
  DevelopmentPracticeRepository();

  List<DevelopmentPractice> practicesForGoal(String goalId) {
    switch (goalId) {
      case DevelopmentCatalog.goalDevelopPatience:
        return DevelopmentCatalog.patiencePractices;
      default:
        return DevelopmentCatalog.practices
            .where((p) => p.status == DevelopmentPracticeStatus.available)
            .toList();
    }
  }

  DevelopmentPractice? byId(String practiceId) {
    for (final practice in DevelopmentCatalog.practices) {
      if (practice.id == practiceId) return practice;
    }
    return null;
  }
}
