import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/catalog/learning_resource.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/learning/data/learning_content_service.dart';
import 'package:taqwa_academy/features/learning/domain/models/learning_content.dart';
import 'package:taqwa_academy/features/learning/domain/models/learning_lesson.dart';
import 'package:taqwa_academy/features/learning/domain/models/learning_progress.dart';
import 'package:taqwa_academy/features/learning/presentation/widgets/learning_content_blocks_list.dart';
import 'package:taqwa_academy/features/learning/presentation/widgets/learning_sources_panel.dart';
import 'package:taqwa_academy/features/learning/presentation/widgets/note_editor_sheet.dart';
import 'package:taqwa_academy/shared/data/learning_progress_repository.dart';
import 'package:taqwa_academy/shared/data/notes_repository.dart';
import 'package:taqwa_academy/shared/domain/learning_note.dart';

class LearningContentScreen extends StatefulWidget {
  const LearningContentScreen({
    super.key,
    required this.resourceId,
    required this.lessonId,
    required this.contentService,
    required this.progressRepository,
    required this.notesRepository,
  });

  final String resourceId;
  final String lessonId;
  final LearningContentService contentService;
  final LearningProgressRepository progressRepository;
  final NotesRepository notesRepository;

  @override
  State<LearningContentScreen> createState() => _LearningContentScreenState();
}

class _LearningContentScreenState extends State<LearningContentScreen> {
  LearningContent? _content;
  LearningLesson? _lesson;
  LearningResource? _resource;
  LearningProgress? _progress;
  List<LearningLesson> _lessons = [];
  LearningLesson? _previousLesson;
  LearningLesson? _nextLesson;
  List<LearningNote> _notes = [];
  bool _loading = true;
  Object? _error;
  Locale? _loadedLocale;
  int _loadGeneration = 0;

  String get _notePositionId =>
      widget.resourceId == LearningProgressRepository.legacyResourceId
          ? widget.lessonId
          : '${widget.resourceId}::${widget.lessonId}';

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
      final content = await widget.contentService.getContent(
        widget.resourceId,
        widget.lessonId,
      );
      final lesson = await widget.contentService.getLesson(
        widget.resourceId,
        widget.lessonId,
      );
      final previous = await widget.contentService.getPreviousLesson(
        widget.resourceId,
        widget.lessonId,
      );
      final next = await widget.contentService.getNextLesson(
        widget.resourceId,
        widget.lessonId,
      );
      final notes = await widget.notesRepository.getNotesForPosition(
        _notePositionId,
      );
      final progressIds =
          lessons
              .where((item) => item.countsTowardsProgress)
              .map((item) => item.id)
              .toList();
      await widget.progressRepository.saveLastPosition(
        widget.resourceId,
        widget.lessonId,
      );
      if (resource.type != LearningResourceType.course) {
        await widget.progressRepository.markLessonCompleted(
          widget.resourceId,
          widget.lessonId,
          lessonIds: progressIds,
        );
      }
      final progress = await widget.progressRepository.getProgress(
        widget.resourceId,
        lessonIds: progressIds,
      );

      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _resource = resource;
        _lessons = lessons;
        _content = content;
        _lesson = lesson;
        _previousLesson = previous;
        _nextLesson = next;
        _progress = progress;
        _notes = notes;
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

  Future<void> _refreshNotes() async {
    final notes = await widget.notesRepository.getNotesForPosition(
      _notePositionId,
    );
    if (!mounted) return;
    setState(() => _notes = notes);
  }

  Future<void> _addNote({int? blockIndex}) async {
    if (_content == null) return;
    final l10n = AppLocalizations.of(context)!;
    final content = _content!;
    final text = await NoteEditorSheet.show(
      context,
      title: '${l10n.addNote} — ${content.title}',
      onSave: (value) async {
        await widget.notesRepository.insertNote(
          LearningNote(
            positionId: _notePositionId,
            positionTitle: content.title,
            text: value,
            createdAt: DateTime.now(),
            blockIndex: blockIndex,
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

    try {
      await widget.notesRepository.deleteNote(note.id!);
      await _refreshNotes();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.noteSaveFailed)));
    }
  }

  Future<void> _openLesson(LearningLesson? lesson) async {
    if (lesson == null || !mounted) return;
    await Navigator.of(context).pushReplacement(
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
  }

  Future<void> _completeLesson() async {
    final progressIds =
        _lessons
            .where((lesson) => lesson.countsTowardsProgress)
            .map((lesson) => lesson.id)
            .toList();
    await widget.progressRepository.markLessonCompleted(
      widget.resourceId,
      widget.lessonId,
      lessonIds: progressIds,
    );
    final progress = await widget.progressRepository.getProgress(
      widget.resourceId,
      lessonIds: progressIds,
    );
    if (!mounted) return;
    setState(() => _progress = progress);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.lessonCompleted)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final content = _content;
    final isCourse = _resource?.type == LearningResourceType.course;
    final lessonIndex = _lessons.indexWhere(
      (lesson) => lesson.id == widget.lessonId,
    );
    final group =
        _resource?.groups
            .where((item) => item.id == _lesson?.groupId)
            .firstOrNull;
    final progressLessons =
        _lessons.where((lesson) => lesson.countsTowardsProgress).toList();
    final completedCount =
        progressLessons
            .where(
              (lesson) =>
                  _progress?.completedLessonIds.contains(lesson.id) ?? false,
            )
            .length;
    final isCompleted =
        _progress?.completedLessonIds.contains(widget.lessonId) ?? false;
    final isModuleSummary = _lesson?.type == LearningLessonType.moduleSummary;

    return Scaffold(
      appBar: AppBar(
        title: Text(_lesson?.title ?? ''),
        actions: [
          IconButton(
            tooltip: l10n.addNote,
            onPressed: content == null ? null : () => _addNote(),
            icon: const Icon(Icons.edit_note_outlined),
          ),
        ],
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null || content == null
              ? _ContentLoadError(
                unavailable:
                    _error is LearningContentException &&
                    (_error! as LearningContentException).error ==
                        LearningContentError.unavailable,
                onRetry: _load,
              )
              : Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 12, 20),
                      children: [
                        if (isCourse) ...[
                          Text(
                            _resource!.title,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (group != null)
                            Text(
                              group.title,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                              ),
                            ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.lessonPosition(
                              lessonIndex + 1,
                              _lessons.length,
                            ),
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Text(
                          content.title,
                          style: GoogleFonts.merriweather(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        if (content.subtitle.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            content.subtitle,
                            textDirection: TextDirection.rtl,
                            style: GoogleFonts.amiri(
                              fontSize: 24,
                              color: AppColors.accent,
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        LearningContentBlocksList(
                          blocks: content.blocks,
                          onAddNote: (index) {
                            final block = content.blocks[index];
                            if (block.type == ContentBlockType.paragraph ||
                                block.type == ContentBlockType.mainText ||
                                block.type == ContentBlockType.introduction) {
                              _addNote(blockIndex: index);
                            }
                          },
                        ),
                        LearningSourcesPanel(sources: content.sources),
                        if (_notes.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          _NotesPanel(
                            notes: _notes,
                            onEdit: _editNote,
                            onDelete: _deleteNote,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (isCourse)
                    isModuleSummary
                        ? _ModuleSummaryFooter(
                          onReturnToCourse: () => Navigator.of(context).pop(),
                        )
                        : _CourseLessonFooter(
                          completed: isCompleted,
                          completedCount: completedCount,
                          totalCount: progressLessons.length,
                          previousLesson: _previousLesson,
                          nextLesson: _nextLesson,
                          onComplete: _completeLesson,
                          onPrevious: () => _openLesson(_previousLesson),
                          onNext: () => _openLesson(_nextLesson),
                          onReturnToCourse: () => Navigator.of(context).pop(),
                        )
                  else
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _addNote(),
                                icon: const Icon(Icons.edit_note_outlined),
                                label: Text(l10n.addNote),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () => _openLesson(_nextLesson),
                                icon: const Icon(Icons.arrow_forward),
                                label: Text(l10n.next),
                              ),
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

class _NotesPanel extends StatelessWidget {
  const _NotesPanel({
    required this.notes,
    required this.onEdit,
    required this.onDelete,
  });

  final List<LearningNote> notes;
  final ValueChanged<LearningNote> onEdit;
  final ValueChanged<LearningNote> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.myNotes,
            style: GoogleFonts.merriweather(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          ...notes.map(
            (note) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text('• ${note.text}')),
                  IconButton(
                    tooltip: l10n.editNote,
                    onPressed: () => onEdit(note),
                    icon: const Icon(Icons.edit_outlined, size: 20),
                  ),
                  IconButton(
                    tooltip: l10n.deleteNote,
                    onPressed: () => onDelete(note),
                    icon: const Icon(Icons.delete_outline, size: 20),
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

class _ModuleSummaryFooter extends StatelessWidget {
  const _ModuleSummaryFooter({required this.onReturnToCourse});

  final VoidCallback onReturnToCourse;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.moduleSummaryHint,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onReturnToCourse,
                icon: const Icon(Icons.arrow_back),
                label: Text(l10n.returnToCourse),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CourseLessonFooter extends StatelessWidget {
  const _CourseLessonFooter({
    required this.completed,
    required this.completedCount,
    required this.totalCount,
    required this.previousLesson,
    required this.nextLesson,
    required this.onComplete,
    required this.onPrevious,
    required this.onNext,
    required this.onReturnToCourse,
  });

  final bool completed;
  final int completedCount;
  final int totalCount;
  final LearningLesson? previousLesson;
  final LearningLesson? nextLesson;
  final VoidCallback onComplete;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onReturnToCourse;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final courseCompleted = totalCount > 0 && completedCount == totalCount;

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.courseProgress(completedCount, totalCount),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: totalCount == 0 ? 0 : completedCount / totalCount,
              minHeight: 7,
              borderRadius: BorderRadius.circular(8),
              backgroundColor: AppColors.accentSoft,
              color: AppColors.primary,
            ),
            const SizedBox(height: 12),
            if (courseCompleted) ...[
              Text(
                l10n.moduleCompleted,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(l10n.courseCompleted),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onReturnToCourse,
                  icon: const Icon(Icons.arrow_back),
                  label: Text(l10n.returnToCourse),
                ),
              ),
            ] else ...[
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: completed ? null : onComplete,
                  icon: Icon(
                    completed ? Icons.check_circle : Icons.task_alt_outlined,
                  ),
                  label: Text(
                    completed ? l10n.lessonCompleted : l10n.completeLesson,
                  ),
                ),
              ),
              if (previousLesson != null) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: onPrevious,
                    icon: const Icon(Icons.arrow_back),
                    label: Text(l10n.previousLesson),
                  ),
                ),
              ],
              if (nextLesson != null) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: onNext,
                    icon: const Icon(Icons.arrow_forward),
                    label: Text(l10n.nextLesson),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ContentLoadError extends StatelessWidget {
  const _ContentLoadError({required this.unavailable, required this.onRetry});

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
