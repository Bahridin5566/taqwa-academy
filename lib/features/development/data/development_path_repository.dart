import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/features/development/data/development_path_date_helper.dart';
import 'package:taqwa_academy/features/development/domain/active_development_path.dart';

class DevelopmentPathRepository {
  DevelopmentPathRepository(this._prefs);

  static const _activePathKey = 'development_active_path';
  static const _completedPathsKey = 'development_completed_paths';

  final SharedPreferences _prefs;

  ActiveDevelopmentPath? get activePath {
    final raw = _prefs.getString(_activePathKey);
    if (raw == null || raw.isEmpty) return null;
    return ActiveDevelopmentPath.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  List<ActiveDevelopmentPath> get completedPaths {
    final raw = _prefs.getString(_completedPathsKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => ActiveDevelopmentPath.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveActive(ActiveDevelopmentPath? path) async {
    if (path == null) {
      await _prefs.remove(_activePathKey);
      return;
    }
    await _prefs.setString(_activePathKey, jsonEncode(path.toJson()));
  }

  Future<ActiveDevelopmentPath> startPath(String goalId) async {
    final existing = activePath;
    if (existing != null && existing.goalId == goalId && existing.isActive) {
      return existing;
    }
    if (existing != null && existing.isActive) {
      throw StateError('Another development path is already active.');
    }

    final path = ActiveDevelopmentPath(
      goalId: goalId,
      status: DevelopmentPathStatus.active,
    );
    await _saveActive(path);
    return path;
  }

  Future<ActiveDevelopmentPath?> updatePath(
    ActiveDevelopmentPath Function(ActiveDevelopmentPath current) update,
  ) async {
    final current = activePath;
    if (current == null) return null;
    final updated = update(current);
    await _saveActive(updated);
    return updated;
  }

  Future<void> setStepIndex(int index) async {
    await updatePath((p) => p.copyWith(currentStepIndex: index));
  }

  Future<void> advanceStep() async {
    await updatePath(
      (p) => p.copyWith(currentStepIndex: p.currentStepIndex + 1),
    );
  }

  Future<void> markChapterRead() async {
    await updatePath((p) => p.copyWith(chapterRead: true));
  }

  Future<void> selectPractice({
    required String practiceId,
    required int durationDays,
  }) async {
    final today = DevelopmentPathDateHelper.todayKey();
    await updatePath(
      (p) => p.copyWith(
        practiceId: practiceId,
        startDate: today,
        durationDays: durationDays,
        completedDates: const [],
        dayNotes: const {},
      ),
    );
  }

  Future<bool> markDayComplete({String? note}) async {
    final current = activePath;
    if (current == null || current.startDate == null) return false;

    final today = DevelopmentPathDateHelper.todayKey();
    if (current.completedDates.contains(today)) return false;

    final updatedDates = [...current.completedDates, today];
    final updatedNotes = Map<String, String>.from(current.dayNotes);
    if (note != null && note.trim().isNotEmpty) {
      updatedNotes[today] = note.trim();
    }

    await updatePath(
      (p) => p.copyWith(completedDates: updatedDates, dayNotes: updatedNotes),
    );
    return true;
  }

  Future<void> pausePath() async {
    await updatePath((p) => p.copyWith(status: DevelopmentPathStatus.paused));
  }

  Future<void> resumePath() async {
    await updatePath((p) => p.copyWith(status: DevelopmentPathStatus.active));
  }

  Future<void> completePath({String personalConclusion = ''}) async {
    final current = activePath;
    if (current == null) return;

    final completed = current.copyWith(
      status: DevelopmentPathStatus.completed,
      completedAt: DateTime.now().toIso8601String(),
      personalConclusion: personalConclusion,
    );

    final history = [...completedPaths, completed];
    await _prefs.setString(
      _completedPathsKey,
      jsonEncode(history.map((p) => p.toJson()).toList()),
    );
    await _saveActive(null);
  }

  Future<void> resetPath() async {
    await _saveActive(null);
  }

  int currentPracticeDay(ActiveDevelopmentPath path) {
    if (path.startDate == null) return 0;
    return DevelopmentPathDateHelper.dayNumberFromStart(
      path.startDate,
    ).clamp(1, path.durationDays);
  }

  bool canMarkToday(ActiveDevelopmentPath path) {
    if (!path.isActive || path.practiceId == null) return false;
    final today = DevelopmentPathDateHelper.todayKey();
    return !path.completedDates.contains(today);
  }

  bool isReadyForFinalReview(ActiveDevelopmentPath path) {
    return DevelopmentPathDateHelper.isPracticePeriodComplete(
      startDate: path.startDate,
      durationDays: path.durationDays,
      markedDays: path.markedDaysCount,
    );
  }
}
