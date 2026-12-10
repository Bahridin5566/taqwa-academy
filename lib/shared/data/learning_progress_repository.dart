import 'package:taqwa_academy/features/learning/domain/models/learning_progress.dart';
import 'package:taqwa_academy/core/catalog/learning_catalog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LearningProgressRepository {
  LearningProgressRepository();

  static const legacyResourceId = 'encyclopedia_character';
  static const _legacyLastPositionKey = 'last_chapter_id';
  static const _legacyReadPrefix = 'read_';

  String _prefix(String resourceId) => 'learning_progress_$resourceId';

  Future<LearningProgress> getProgress(
    String resourceId, {
    Iterable<String> lessonIds = const [],
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final prefix = _prefix(resourceId);
    var lastPositionId = prefs.getString('${prefix}_last_position');
    final completed =
        prefs.getStringList('${prefix}_completed')?.toSet() ?? <String>{};

    if (resourceId == legacyResourceId) {
      lastPositionId ??= prefs.getString(_legacyLastPositionKey);
      for (final lessonId in lessonIds) {
        if (prefs.getBool('$_legacyReadPrefix$lessonId') == true) {
          completed.add(lessonId);
        }
      }
      if (lastPositionId != null || completed.isNotEmpty) {
        await _save(
          prefs,
          LearningProgress(
            resourceId: resourceId,
            lastPositionId: lastPositionId,
            completedLessonIds: completed,
          ),
        );
      }
    }

    final updatedAtRaw = prefs.getString('${prefix}_updated_at');
    final startedAtRaw = prefs.getString('${prefix}_started_at');
    final completedAtRaw = prefs.getString('${prefix}_completed_at');
    final validIds = lessonIds.toSet();
    final calculatedProgress =
        validIds.isEmpty
            ? 0.0
            : completed.where(validIds.contains).length / validIds.length;
    final storedProgress = prefs.getDouble('${prefix}_overall_progress');
    return LearningProgress(
      resourceId: resourceId,
      lastPositionId: lastPositionId,
      completedLessonIds: completed,
      positionOffset: prefs.getDouble('${prefix}_position_offset'),
      startedAt: startedAtRaw == null ? null : DateTime.tryParse(startedAtRaw),
      updatedAt: updatedAtRaw == null ? null : DateTime.tryParse(updatedAtRaw),
      completedAt:
          completedAtRaw == null ? null : DateTime.tryParse(completedAtRaw),
      overallProgress:
          validIds.isEmpty ? (storedProgress ?? 0.0) : calculatedProgress,
    );
  }

  Future<void> saveLastPosition(
    String resourceId,
    String lessonId, {
    double? positionOffset,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getProgress(resourceId);
    final now = DateTime.now();
    await _save(
      prefs,
      current.copyWith(
        lastPositionId: lessonId,
        positionOffset: positionOffset,
        startedAt: current.startedAt ?? now,
        updatedAt: now,
      ),
    );

    if (resourceId == legacyResourceId) {
      await prefs.setString(_legacyLastPositionKey, lessonId);
    }
  }

  Future<void> markLessonCompleted(
    String resourceId,
    String lessonId, {
    Iterable<String> lessonIds = const [],
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getProgress(resourceId, lessonIds: lessonIds);
    final completed = {...current.completedLessonIds, lessonId};
    final progressIds = lessonIds.toSet();
    final overallProgress =
        progressIds.isEmpty
            ? current.overallProgress
            : completed.where(progressIds.contains).length / progressIds.length;
    final now = DateTime.now();
    await _save(
      prefs,
      current.copyWith(
        completedLessonIds: completed,
        startedAt: current.startedAt ?? now,
        updatedAt: now,
        completedAt:
            overallProgress >= 1
                ? current.completedAt ?? now
                : current.completedAt,
        overallProgress: overallProgress,
      ),
    );

    if (resourceId == legacyResourceId) {
      await prefs.setBool('$_legacyReadPrefix$lessonId', true);
    }
  }

  Future<void> resetProgress(String resourceId) async {
    final prefs = await SharedPreferences.getInstance();
    final prefix = _prefix(resourceId);
    for (final suffix in [
      'last_position',
      'completed',
      'position_offset',
      'started_at',
      'updated_at',
      'completed_at',
      'overall_progress',
    ]) {
      await prefs.remove('${prefix}_$suffix');
    }
  }

  static const _prayerCourseResetKey =
      'learning_progress_prayer_step_by_step_reset_7a';
  static const dailyPrayersOverviewResourceId = 'daily_prayers_overview';
  static const _dailyPrayersOverviewRemovedKey =
      'learning_progress_daily_prayers_overview_removed_7b';

  /// One-time reset after stage 7A content purge.
  Future<void> ensurePrayerCourseContentReset() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_prayerCourseResetKey) == true) return;
    await resetProgress(LearningCatalog.prayerCourseResourceId);
    await prefs.setBool(_prayerCourseResetKey, true);
  }

  /// One-time cleanup after stage 7B removed daily_prayers_overview.
  Future<void> ensureDailyPrayersOverviewRemoved() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_dailyPrayersOverviewRemovedKey) == true) return;
    await resetProgress(dailyPrayersOverviewResourceId);
    await prefs.setBool(_dailyPrayersOverviewRemovedKey, true);
  }

  Future<void> _save(SharedPreferences prefs, LearningProgress progress) async {
    final prefix = _prefix(progress.resourceId);
    if (progress.lastPositionId != null) {
      await prefs.setString(
        '${prefix}_last_position',
        progress.lastPositionId!,
      );
    } else {
      await prefs.remove('${prefix}_last_position');
    }
    await prefs.setStringList(
      '${prefix}_completed',
      progress.completedLessonIds.toList()..sort(),
    );
    if (progress.positionOffset != null) {
      await prefs.setDouble(
        '${prefix}_position_offset',
        progress.positionOffset!,
      );
    } else {
      await prefs.remove('${prefix}_position_offset');
    }
    if (progress.startedAt != null) {
      await prefs.setString(
        '${prefix}_started_at',
        progress.startedAt!.toIso8601String(),
      );
    } else {
      await prefs.remove('${prefix}_started_at');
    }
    if (progress.completedAt != null) {
      await prefs.setString(
        '${prefix}_completed_at',
        progress.completedAt!.toIso8601String(),
      );
    } else {
      await prefs.remove('${prefix}_completed_at');
    }
    await prefs.setDouble(
      '${prefix}_overall_progress',
      progress.overallProgress.clamp(0.0, 1.0).toDouble(),
    );
    await prefs.setString(
      '${prefix}_updated_at',
      (progress.updatedAt ?? DateTime.now()).toIso8601String(),
    );
  }
}
