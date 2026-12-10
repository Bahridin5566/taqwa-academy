import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/navigation/resource_navigator.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/development/data/development_catalog.dart';
import 'package:taqwa_academy/features/development/domain/active_development_path.dart';
import 'package:taqwa_academy/features/development/presentation/development_strings.dart';
import 'package:taqwa_academy/features/development/presentation/widgets/patience_ui_widgets.dart';

class PathCompletionScreen extends StatefulWidget {
  const PathCompletionScreen({
    super.key,
    required this.deps,
    required this.resourceNavigator,
    required this.onGoalChanged,
    this.completedPathIndex,
  });

  final AppDependencies deps;
  final ResourceNavigator resourceNavigator;
  final VoidCallback onGoalChanged;
  final int? completedPathIndex;

  @override
  State<PathCompletionScreen> createState() => _PathCompletionScreenState();
}

class _PathCompletionScreenState extends State<PathCompletionScreen> {
  final _conclusionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final path = _displayPath;
    if (path != null && path.personalConclusion.isNotEmpty) {
      _conclusionController.text = path.personalConclusion;
    }
  }

  @override
  void dispose() {
    _conclusionController.dispose();
    super.dispose();
  }

  bool get _isReadOnly => widget.completedPathIndex != null;

  ActiveDevelopmentPath? get _displayPath {
    if (widget.completedPathIndex != null) {
      final completed = widget.deps.developmentPathRepository.completedPaths;
      final index = widget.completedPathIndex!;
      if (index < 0 || index >= completed.length) return null;
      return completed[index];
    }
    return widget.deps.developmentPathRepository.activePath;
  }

  Future<void> _finishPath() async {
    await widget.deps.developmentPathService.completePath(
      personalConclusion: _conclusionController.text.trim(),
    );
    widget.onGoalChanged();
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _repeatPractice() async {
    final path = widget.deps.developmentPathRepository.activePath;
    if (path == null || path.practiceId == null) return;
    await widget.deps.developmentPathRepository.selectPractice(
      practiceId: path.practiceId!,
      durationDays: path.durationDays,
    );
    await widget.deps.developmentPathService.setStepIndex(3);
    widget.onGoalChanged();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.dailyPractice);
  }

  Future<void> _switchPractice() async {
    await widget.deps.developmentPathService.setStepIndex(2);
    widget.onGoalChanged();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.practiceSelection);
  }

  void _openChapter() {
    widget.resourceNavigator.openPosition(
      resourceId: DevelopmentCatalog.resourceEncyclopedia,
      positionId: DevelopmentCatalog.patienceChapterId,
    );
  }

  void _openRelated(String chapterId) {
    widget.resourceNavigator.openPosition(
      resourceId: DevelopmentCatalog.resourceEncyclopedia,
      positionId: chapterId,
    );
  }

  List<({String promptId, String answer})> _finalAnswers(String goalId) {
    final repo = widget.deps.selfReflectionRepository;
    return DevelopmentCatalog.patienceFinalPromptIds
        .map((promptId) {
          final entry = repo.byPrompt(goalId, promptId);
          if (entry == null || entry.answer.trim().isEmpty) return null;
          return (promptId: promptId, answer: entry.answer);
        })
        .whereType<({String promptId, String answer})>()
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final strings = DevelopmentStrings(l10n);
    final path = _displayPath;

    if (path == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.pathSummaryTitle)),
        body: PatienceEmptyState(
          title: l10n.noActivePath,
          message: l10n.noActiveGoalMessage,
        ),
      );
    }

    final reflections = widget.deps.selfReflectionRepository.forGoal(
      DevelopmentCatalog.goalDevelopPatience,
    );
    final finalAnswers = _finalAnswers(DevelopmentCatalog.goalDevelopPatience);
    final practiceTitle =
        path.practiceId != null
            ? strings.practiceTitle(path.practiceId!)
            : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.pathSummaryTitle),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primaryDark,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Text(
            strings.goalTitle(DevelopmentCatalog.goalDevelopPatience),
            style: GoogleFonts.merriweather(
              color: AppColors.primaryDark,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          _StatTile(
            label: l10n.daysMarked(path.markedDaysCount, path.durationDays),
          ),
          _StatTile(label: l10n.reflectionsCount(reflections.length)),
          if (practiceTitle != null) _StatTile(label: practiceTitle),
          if (path.startDate != null)
            _StatTile(label: l10n.pathStartedOn(path.startDate!)),
          if (_isReadOnly && path.completedAt != null)
            _StatTile(label: l10n.pathCompletedLabel),
          const SizedBox(height: 20),
          SectionLabel(text: l10n.finalReviewQuestionsTitle),
          const SizedBox(height: 8),
          if (finalAnswers.isEmpty)
            Text(
              l10n.noReflectionsYet,
              style: const TextStyle(color: AppColors.textMuted),
            )
          else
            ...finalAnswers.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.divider),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.reflectionPrompt(item.promptId),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(item.answer),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 20),
          SectionLabel(text: l10n.yourReflections),
          const SizedBox(height: 8),
          if (reflections.isEmpty)
            Text(
              l10n.noReflectionsYet,
              style: const TextStyle(color: AppColors.textMuted),
            )
          else
            ...reflections
                .take(5)
                .map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.divider),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.reflectionPrompt(entry.promptId),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(entry.answer),
                        ],
                      ),
                    ),
                  ),
                ),
          const SizedBox(height: 20),
          TextField(
            controller: _conclusionController,
            readOnly: _isReadOnly,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: l10n.personalConclusionLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          if (!_isReadOnly) ...[
            const SizedBox(height: 20),
            SectionLabel(text: l10n.continueDevelopmentOptions),
            const SizedBox(height: 10),
            if (path.practiceId != null)
              OutlinedButton(
                onPressed: _repeatPractice,
                child: Text(l10n.repeatPractice),
              ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _switchPractice,
              child: Text(l10n.chooseAnotherPractice),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _openChapter,
              child: Text(l10n.returnToSabrChapter),
            ),
            const SizedBox(height: 16),
            SectionLabel(text: l10n.relatedMaterials),
            const SizedBox(height: 8),
            ...DevelopmentCatalog.patienceRelatedChapterIds.map((chapterId) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () => _openRelated(chapterId),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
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
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            strings.relatedChapterDescription(chapterId),
                            style: GoogleFonts.sourceSerif4(
                              color: AppColors.textMuted,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _finishPath,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
              ),
              child: Text(l10n.finishPath),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(label, style: const TextStyle(fontSize: 15)),
    );
  }
}
