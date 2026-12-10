import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/catalog/learning_resource.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/learning/data/learning_content_service.dart';
import 'package:taqwa_academy/features/learning/domain/models/learning_lesson.dart';
import 'package:taqwa_academy/features/learning/domain/models/learning_progress.dart';
import 'package:taqwa_academy/features/learning/presentation/screens/learning_content_screen.dart';
import 'package:taqwa_academy/features/learning/presentation/widgets/course_preparing_view.dart';
import 'package:taqwa_academy/shared/data/learning_progress_repository.dart';
import 'package:taqwa_academy/shared/data/notes_repository.dart';

class LearningResourceContentsScreen extends StatefulWidget {
  const LearningResourceContentsScreen({
    super.key,
    required this.resourceId,
    required this.contentService,
    required this.progressRepository,
    required this.notesRepository,
  });

  final String resourceId;
  final LearningContentService contentService;
  final LearningProgressRepository progressRepository;
  final NotesRepository notesRepository;

  @override
  State<LearningResourceContentsScreen> createState() =>
      _LearningResourceContentsScreenState();
}

class _LearningResourceContentsScreenState
    extends State<LearningResourceContentsScreen> {
  LearningResource? _resource;
  List<LearningLesson> _lessons = [];
  LearningProgress? _progress;
  bool _loading = true;
  Object? _error;
  Locale? _loadedLocale;
  int _loadGeneration = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (_loadedLocale != locale) {
      _loadedLocale = locale;
      _load();
    }
  }

  Future<void> _load() async {
    final generation = ++_loadGeneration;
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final resource = await widget.contentService.getResource(
        widget.resourceId,
      );
      final lessons = await widget.contentService.getLessons(widget.resourceId);
      final progressIds =
          lessons
              .where((lesson) => lesson.countsTowardsProgress)
              .map((lesson) => lesson.id)
              .toList();
      final progress = await widget.progressRepository.getProgress(
        widget.resourceId,
        lessonIds: progressIds,
      );
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _resource = resource;
        _lessons = lessons;
        _progress = progress;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  String _groupTitle(String? groupId) {
    if (groupId == null) return '';
    final group =
        _resource?.groups.where((item) => item.id == groupId).firstOrNull;
    if (group == null) return '';
    return group.subtitle.isEmpty
        ? group.title
        : '${group.title} — ${group.subtitle}';
  }

  Future<void> _openLesson(LearningLesson lesson) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder:
            (_) => LearningContentScreen(
              resourceId: widget.resourceId,
              lessonId: lesson.id,
              contentService: widget.contentService,
              progressRepository: widget.progressRepository,
              notesRepository: widget.notesRepository,
            ),
      ),
    );
    await _load();
  }

  Future<void> _openCourseAction() async {
    if (_lessons.isEmpty) return;
    final progressLessons =
        _lessons.where((lesson) => lesson.countsTowardsProgress).toList();
    final progress = _progress;
    final isComplete =
        progressLessons.isNotEmpty &&
        progressLessons.every(
          (lesson) => progress?.completedLessonIds.contains(lesson.id) ?? false,
        );
    if (isComplete) {
      await widget.progressRepository.resetProgress(widget.resourceId);
    }
    final target =
        progressLessons.where((lesson) {
          return !(_progress?.completedLessonIds.contains(lesson.id) ?? false);
        }).firstOrNull ??
        progressLessons.firstOrNull ??
        _lessons.first;
    await _openLesson(target);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final resource = _resource;
    final isPreparing =
        resource?.isPreparing == true ||
        (resource?.type == LearningResourceType.course && _lessons.isEmpty);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          resource?.type == LearningResourceType.course
              ? l10n.courseTypeLabel
              : l10n.materialContents,
        ),
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null || resource == null
              ? _ResourceLoadError(
                unavailable:
                    _error is LearningContentException &&
                    (_error! as LearningContentException).error ==
                        LearningContentError.unavailable,
                onRetry: _load,
              )
              : isPreparing
              ? CoursePreparingView(
                onBackToLearning: () => Navigator.of(context).pop(),
              )
              : ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                children: [
                  if (_resource!.type == LearningResourceType.course)
                    _CourseHeader(
                      resource: _resource!,
                      lessons: _lessons,
                      progress:
                          _progress ??
                          LearningProgress(
                            resourceId: widget.resourceId,
                            completedLessonIds: const {},
                          ),
                      onAction: _openCourseAction,
                    )
                  else
                    _ResourceHeader(resource: _resource!),
                  const SizedBox(height: 20),
                  ...List.generate(_lessons.length, (index) {
                    final lesson = _lessons[index];
                    final previous = index == 0 ? null : _lessons[index - 1];
                    final showGroup =
                        index == 0 || previous?.groupId != lesson.groupId;
                    final groupTitle = _groupTitle(lesson.groupId);
                    final completed =
                        _progress?.completedLessonIds.contains(lesson.id) ??
                        false;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showGroup && groupTitle.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _resource!.type == LearningResourceType.course
                                      ? '${l10n.moduleLabel} ${_resource!.groups.indexWhere((group) => group.id == lesson.groupId) + 1}: $groupTitle'
                                      : groupTitle,
                                  style: GoogleFonts.merriweather(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                                if (_resource!.groups
                                        .where(
                                          (group) => group.id == lesson.groupId,
                                        )
                                        .firstOrNull
                                        ?.description
                                        .isNotEmpty ??
                                    false) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    _resource!.groups
                                        .where(
                                          (group) => group.id == lesson.groupId,
                                        )
                                        .first
                                        .description,
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  completed
                                      ? AppColors.primary
                                      : AppColors.accentSoft,
                              child:
                                  lesson.type ==
                                          LearningLessonType.moduleSummary
                                      ? Icon(
                                        Icons.fact_check_outlined,
                                        color:
                                            completed
                                                ? Colors.white
                                                : AppColors.primary,
                                        size: 20,
                                      )
                                      : Text(
                                        '${lesson.order}',
                                        style: TextStyle(
                                          color:
                                              completed
                                                  ? Colors.white
                                                  : AppColors.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                            ),
                            title: Text(lesson.title),
                            subtitle:
                                lesson.subtitle.isEmpty
                                    ? null
                                    : Text(
                                      lesson.subtitle,
                                      textDirection: TextDirection.rtl,
                                    ),
                            trailing:
                                completed
                                    ? const Icon(
                                      Icons.check_circle,
                                      color: AppColors.primary,
                                    )
                                    : const Icon(Icons.chevron_right),
                            onTap: () => _openLesson(lesson),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    );
                  }),
                ],
              ),
    );
  }
}

class _ResourceHeader extends StatelessWidget {
  const _ResourceHeader({required this.resource});

  final LearningResource resource;

  @override
  Widget build(BuildContext context) {
    final coverPath = resource.cover.assetPath;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 64,
                height: 82,
                child:
                    coverPath == null
                        ? const ColoredBox(
                          color: AppColors.accentSoft,
                          child: Icon(
                            Icons.menu_book_outlined,
                            color: AppColors.primary,
                            size: 30,
                          ),
                        )
                        : Image.asset(
                          coverPath,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (_, __, ___) => const ColoredBox(
                                color: AppColors.accentSoft,
                                child: Icon(
                                  Icons.menu_book_outlined,
                                  color: AppColors.primary,
                                ),
                              ),
                        ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    resource.title,
                    style: GoogleFonts.merriweather(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                      height: 1.3,
                    ),
                  ),
                  if (resource.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      resource.subtitle,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CourseHeader extends StatelessWidget {
  const _CourseHeader({
    required this.resource,
    required this.lessons,
    required this.progress,
    required this.onAction,
  });

  final LearningResource resource;
  final List<LearningLesson> lessons;
  final LearningProgress progress;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final progressLessons =
        lessons.where((lesson) => lesson.countsTowardsProgress).toList();
    final completed =
        progressLessons
            .where((lesson) => progress.completedLessonIds.contains(lesson.id))
            .length;
    final total = progressLessons.length;
    final fraction = total == 0 ? 0.0 : completed / total;
    final actionLabel =
        completed == 0
            ? l10n.startCourse
            : completed == total
            ? l10n.restartCourse
            : l10n.continueCourse;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: AppColors.accentSoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.school_outlined,
                    color: AppColors.primary,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        resource.title,
                        style: GoogleFonts.merriweather(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        resource.subtitle,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _MetadataChip(
                  icon: Icons.view_module_outlined,
                  label: l10n.moduleCount(
                    resource.groups
                        .where((group) => group.isVisibleToUser)
                        .length,
                  ),
                ),
                _MetadataChip(
                  icon: Icons.menu_book_outlined,
                  label: l10n.lessonCount(total),
                ),
                if (resource.estimatedMinutes != null)
                  _MetadataChip(
                    icon: Icons.schedule_outlined,
                    label: l10n.estimatedMinutes(resource.estimatedMinutes!),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              l10n.courseProgress(completed, total),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: fraction,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
              backgroundColor: AppColors.accentSoft,
              color: AppColors.primary,
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onAction,
                icon: Icon(
                  completed == total && total > 0
                      ? Icons.replay
                      : Icons.play_arrow,
                ),
                label: Text(actionLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetadataChip extends StatelessWidget {
  const _MetadataChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: AppColors.accentSoft.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    ),
  );
}

class _ResourceLoadError extends StatelessWidget {
  const _ResourceLoadError({required this.unavailable, required this.onRetry});

  final bool unavailable;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppColors.textMuted,
              size: 48,
            ),
            const SizedBox(height: 14),
            Text(
              unavailable
                  ? l10n.materialLocaleUnavailable
                  : l10n.contentLoadError,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}
