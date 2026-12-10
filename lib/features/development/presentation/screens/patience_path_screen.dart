import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/navigation/resource_navigator.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/development/data/development_catalog.dart';
import 'package:taqwa_academy/features/development/domain/active_development_path.dart';
import 'package:taqwa_academy/features/development/domain/self_reflection_entry.dart';
import 'package:taqwa_academy/features/development/presentation/development_strings.dart';
import 'package:taqwa_academy/features/development/presentation/widgets/patience_ui_widgets.dart';
import 'package:taqwa_academy/shared/presentation/widgets/managed_text_field_dialog.dart';

/// Unified goal center for develop_patience — content, practice, notes in one place.
class PatiencePathScreen extends StatefulWidget {
  const PatiencePathScreen({
    super.key,
    required this.deps,
    required this.resourceNavigator,
    required this.onGoalChanged,
  });

  final AppDependencies deps;
  final ResourceNavigator resourceNavigator;
  final VoidCallback onGoalChanged;

  @override
  State<PatiencePathScreen> createState() => _PatiencePathScreenState();
}

class _PatiencePathScreenState extends State<PatiencePathScreen> {
  final _noteController = TextEditingController();
  bool _marking = false;
  String? _markMessage;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _reload() => setState(() {});

  ActiveDevelopmentPath? get _path =>
      widget.deps.developmentPathRepository.activePath;

  Future<void> _ensurePath() async {
    if (_path == null) {
      await widget.deps.developmentPathService.activateGoal(
        DevelopmentCatalog.goalDevelopPatience,
      );
      widget.onGoalChanged();
      _reload();
    }
  }

  void _openChapter([String? chapterId]) {
    widget.resourceNavigator.openPosition(
      resourceId: DevelopmentCatalog.resourceEncyclopedia,
      positionId: chapterId ?? DevelopmentCatalog.patienceChapterId,
    );
  }

  Future<void> _selectPractice(String practiceId) async {
    await _ensurePath();
    await widget.deps.developmentPathRepository.selectPractice(
      practiceId: practiceId,
      durationDays: 7,
    );
    widget.onGoalChanged();
    _reload();
  }

  Future<void> _markToday() async {
    final path = _path;
    if (path == null || path.practiceId == null) return;

    setState(() {
      _marking = true;
      _markMessage = null;
    });

    final marked = await widget.deps.developmentPathRepository.markDayComplete(
      note: _noteController.text,
    );

    if (!mounted) return;
    setState(() {
      _marking = false;
      _markMessage =
          marked
              ? AppLocalizations.of(context)!.practiceMarkedSuccess
              : AppLocalizations.of(context)!.alreadyMarkedToday;
      if (marked) _noteController.clear();
    });
    if (marked) widget.onGoalChanged();
  }

  Future<void> _confirmReset() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(l10n.resetPathTitle),
            content: Text(l10n.resetPathMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.resetPathConfirm),
              ),
            ],
          ),
    );
    if (confirmed == true) {
      await widget.deps.developmentPathService.resetPathWithGoal();
      widget.onGoalChanged();
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  void _openSelfAssessment() {
    Navigator.of(context)
        .pushNamed(
          AppRoutes.selfReflection,
          arguments: {
            'goalId': DevelopmentCatalog.goalDevelopPatience,
            'promptIds': DevelopmentCatalog.patienceAwarenessPromptIds,
            'advanceOnComplete': false,
          },
        )
        .then((_) => _reload());
  }

  Future<void> _editEntry(SelfReflectionEntry entry) async {
    final l10n = AppLocalizations.of(context)!;
    final text = await ManagedTextFieldDialog.show(
      context,
      title: l10n.editReflection,
      cancelLabel: l10n.cancel,
      saveLabel: l10n.save,
      initialText: entry.answer,
      maxLines: 4,
      hintText: l10n.reflectionHint,
    );
    if (!mounted || text == null) return;
    await widget.deps.selfReflectionRepository.save(
      goalId: entry.goalId,
      promptId: entry.promptId,
      answer: text,
      existingId: entry.id,
      practiceId: entry.practiceId,
    );
    _reload();
  }

  Future<void> _deleteEntry(SelfReflectionEntry entry) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(l10n.deleteReflection),
            content: Text(l10n.deleteReflectionMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.deleteReflection),
              ),
            ],
          ),
    );
    if (confirmed == true) {
      await widget.deps.selfReflectionRepository.delete(entry.id);
      _reload();
    }
  }

  void _showPracticePicker(AppLocalizations l10n, DevelopmentStrings strings) {
    final practices = widget.deps.developmentPracticeRepository
        .practicesForGoal(DevelopmentCatalog.goalDevelopPatience);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder:
          (ctx) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.choosePractice,
                    style: GoogleFonts.merriweather(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...practices.map((p) {
                    return ListTile(
                      title: Text(strings.practiceTitle(p.id)),
                      subtitle: Text(
                        strings.practiceWhatToDo(p.id),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        _selectPractice(p.id);
                      },
                    );
                  }),
                ],
              ),
            ),
          ),
    );
  }

  int _awarenessAnsweredCount() {
    final repo = widget.deps.selfReflectionRepository;
    var count = 0;
    for (final id in DevelopmentCatalog.patienceAwarenessPromptIds) {
      final e = repo.byPrompt(DevelopmentCatalog.goalDevelopPatience, id);
      if (e != null && e.answer.trim().isNotEmpty) count++;
    }
    return count;
  }

  String _selfAssessmentStatus(AppLocalizations l10n) {
    final count = _awarenessAnsweredCount();
    final total = DevelopmentCatalog.patienceAwarenessPromptIds.length;
    if (count == 0) return l10n.patienceSelfAssessmentEmpty;
    if (count >= total) return l10n.patienceSelfAssessmentFilled;
    return l10n.patienceSelfAssessmentDraft;
  }

  String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d.$m.${date.year}';
  }

  String _preview(String text) {
    if (text.length <= 60) return text;
    return '${text.substring(0, 60)}…';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final strings = DevelopmentStrings(l10n);
    final path = _path;
    final practices = widget.deps.developmentPracticeRepository
        .practicesForGoal(DevelopmentCatalog.goalDevelopPatience);
    final reflections =
        widget.deps.selfReflectionRepository
            .forGoal(DevelopmentCatalog.goalDevelopPatience)
            .take(3)
            .toList();
    final canMark =
        path != null &&
        path.practiceId != null &&
        widget.deps.developmentPathRepository.canMarkToday(path);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.goalTitle(DevelopmentCatalog.goalDevelopPatience)),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primaryDark,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          // Header
          Text(
            strings.goalTitle(DevelopmentCatalog.goalDevelopPatience),
            style: GoogleFonts.merriweather(
              color: AppColors.primaryDark,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.patienceGoalHeaderDesc,
            style: GoogleFonts.sourceSerif4(
              color: AppColors.textMuted,
              fontSize: 15,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _MetaChip(label: l10n.patienceGoalAreaLabel),
              _MetaChip(label: l10n.patienceGoalReadingTime),
              if (path?.practiceId != null)
                _MetaChip(
                  label: l10n.patiencePracticeStatusActive(
                    strings.practiceTitle(path!.practiceId!),
                  ),
                )
              else
                _MetaChip(label: l10n.patiencePracticeStatusNone),
            ],
          ),
          const SizedBox(height: 24),

          // What is sabr
          SectionLabel(text: l10n.patienceWhatIsSabrTitle),
          const SizedBox(height: 10),
          Text(
            l10n.patienceWhatIsSabrBody,
            style: GoogleFonts.sourceSerif4(fontSize: 15, height: 1.5),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _openChapter(),
            icon: const Icon(Icons.menu_book_outlined),
            label: Text(l10n.openFullSabrChapter),
          ),
          const SizedBox(height: 24),

          // Why important
          SectionLabel(text: l10n.patienceWhyImportantTitle),
          const SizedBox(height: 10),
          ...strings.patienceWhyImportantItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(color: AppColors.primary)),
                  Expanded(
                    child: Text(
                      item,
                      style: GoogleFonts.sourceSerif4(
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Life examples
          SectionLabel(text: l10n.patienceLifeExamplesTitle),
          const SizedBox(height: 10),
          ...strings.patienceLifeExamples.map(
            (ex) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ex.situation,
                      style: GoogleFonts.merriweather(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ex.response,
                      style: GoogleFonts.sourceSerif4(
                        fontSize: 14,
                        color: AppColors.textMuted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Mistakes
          SectionLabel(text: l10n.patienceMistakesTitle),
          const SizedBox(height: 10),
          ...strings.patienceCommonMistakes.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.mistake,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      m.fix,
                      style: GoogleFonts.sourceSerif4(
                        fontSize: 14,
                        color: AppColors.textMuted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Practice today
          SectionLabel(text: l10n.patiencePracticeTodayTitle),
          const SizedBox(height: 10),
          if (path?.practiceId == null) ...[
            Text(
              l10n.choosePracticeSubtitle,
              style: GoogleFonts.sourceSerif4(
                color: AppColors.textMuted,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  practices
                      .map(
                        (p) => ActionChip(
                          label: Text(strings.practiceTitle(p.id)),
                          onPressed: () => _selectPractice(p.id),
                        ),
                      )
                      .toList(),
            ),
          ] else ...[
            Text(
              strings.practiceTitle(path!.practiceId!),
              style: GoogleFonts.merriweather(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              strings.practiceWhatToDo(path.practiceId!),
              style: GoogleFonts.sourceSerif4(fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.todayPracticeLabel(strings.practiceTitle(path.practiceId!)),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: l10n.optionalNoteLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: canMark && !_marking ? _markToday : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 44),
              ),
              child:
                  _marking
                      ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                      : Text(l10n.markPracticeDone),
            ),
            if (_markMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _markMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.primary),
              ),
            ],
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => _showPracticePicker(l10n, strings),
              child: Text(l10n.patienceChangePractice),
            ),
            if (path.markedDaysCount > 0)
              Text(
                l10n.daysMarked(path.markedDaysCount, path.durationDays),
                style: const TextStyle(color: AppColors.textMuted),
              ),
          ],
          const SizedBox(height: 24),

          // Self assessment (optional)
          SectionLabel(text: l10n.patienceSelfAssessmentTitle),
          const SizedBox(height: 8),
          Text(
            _selfAssessmentStatus(l10n),
            style: GoogleFonts.sourceSerif4(color: AppColors.textMuted),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: _openSelfAssessment,
            child: Text(l10n.openSelfAssessment),
          ),
          const SizedBox(height: 24),

          // My notes
          SectionLabel(text: l10n.patienceMyNotesTitle),
          const SizedBox(height: 10),
          if (reflections.isEmpty)
            Text(
              l10n.noReflectionsEmptyMessage,
              style: const TextStyle(color: AppColors.textMuted),
            )
          else
            ...reflections.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.divider),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.reflectionDateLabel(_formatDate(entry.date)),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _preview(entry.answer),
                        style: GoogleFonts.sourceSerif4(fontSize: 14),
                      ),
                      Row(
                        children: [
                          TextButton(
                            onPressed: () => _editEntry(entry),
                            child: Text(l10n.editReflection),
                          ),
                          TextButton(
                            onPressed: () => _deleteEntry(entry),
                            child: Text(l10n.deleteReflection),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed:
                  () =>
                      Navigator.of(context).pushNamed(AppRoutes.myReflections),
              child: Text(l10n.viewAllNotes),
            ),
          ),
          const SizedBox(height: 24),

          // Related materials
          SectionLabel(text: l10n.relatedMaterialsTitle),
          const SizedBox(height: 10),
          ...DevelopmentCatalog.patienceGoalMaterialChapterIds.map((chapterId) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: () => _openChapter(chapterId),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.relatedChapterTitle(chapterId),
                          style: GoogleFonts.merriweather(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          strings.relatedChapterDescription(chapterId),
                          style: GoogleFonts.sourceSerif4(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton(
                            onPressed: () => _openChapter(chapterId),
                            child: Text(l10n.openChapter),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 24),

          // My work footer
          SectionLabel(text: l10n.patienceMyWorkTitle),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.accentSoft.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (path?.practiceId != null)
                  Text(strings.practiceTitle(path!.practiceId!)),
                if (path != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    l10n.daysMarked(path.markedDaysCount, path.durationDays),
                  ),
                  Text(
                    l10n.reflectionsCount(
                      widget.deps.selfReflectionRepository
                          .forGoal(DevelopmentCatalog.goalDevelopPatience)
                          .length,
                    ),
                  ),
                  if (path.startDate != null)
                    Text(l10n.pathStartedOn(path.startDate!)),
                ],
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: _confirmReset,
                  child: Text(l10n.resetPathTitle),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.divider.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
      ),
    );
  }
}
