import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/development/data/development_catalog.dart';
import 'package:taqwa_academy/features/development/data/development_path_date_helper.dart';
import 'package:taqwa_academy/features/development/presentation/development_strings.dart';
import 'package:taqwa_academy/features/development/presentation/widgets/patience_ui_widgets.dart';

class DailyPracticeScreen extends StatefulWidget {
  const DailyPracticeScreen({
    super.key,
    required this.deps,
    required this.onGoalChanged,
  });

  final AppDependencies deps;
  final VoidCallback onGoalChanged;

  @override
  State<DailyPracticeScreen> createState() => _DailyPracticeScreenState();
}

class _DailyPracticeScreenState extends State<DailyPracticeScreen> {
  final _noteController = TextEditingController();
  final _reflectionController = TextEditingController();
  bool _saving = false;
  String? _message;

  @override
  void dispose() {
    _noteController.dispose();
    _reflectionController.dispose();
    super.dispose();
  }

  void _reload() => setState(() {});

  String _dailyPromptId() {
    final path = widget.deps.developmentPathRepository.activePath;
    if (path == null) return DevelopmentCatalog.patienceDailyPromptIds.first;
    final day = widget.deps.developmentPathRepository.currentPracticeDay(path);
    final prompts = DevelopmentCatalog.patienceDailyPromptIds;
    return prompts[(day - 1).clamp(0, prompts.length - 1)];
  }

  Future<void> _markComplete({bool includeReflection = true}) async {
    final path = widget.deps.developmentPathRepository.activePath;
    if (path == null) return;

    setState(() {
      _saving = true;
      _message = null;
    });

    final marked = await widget.deps.developmentPathRepository.markDayComplete(
      note: _noteController.text,
    );

    if (!marked) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _message = AppLocalizations.of(context)!.alreadyMarkedToday;
      });
      return;
    }

    if (includeReflection) {
      final reflection = _reflectionController.text.trim();
      if (reflection.isNotEmpty) {
        await widget.deps.selfReflectionRepository.save(
          goalId: DevelopmentCatalog.goalDevelopPatience,
          promptId: _dailyPromptId(),
          answer: reflection,
          practiceId: path.practiceId,
        );
      }
    }

    if (!mounted) return;
    widget.onGoalChanged();
    setState(() {
      _saving = false;
      _message = AppLocalizations.of(context)!.practiceCompleted;
      _noteController.clear();
      _reflectionController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final strings = DevelopmentStrings(l10n);
    final path = widget.deps.developmentPathRepository.activePath;

    if (path == null || path.practiceId == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.dailyPracticeTitle)),
        body: PatienceEmptyState(
          title: l10n.noActivePracticeTitle,
          message: l10n.noActivePracticeMessage,
          actionLabel: l10n.goToPracticeSelection,
          onAction:
              () => Navigator.of(
                context,
              ).pushReplacementNamed(AppRoutes.practiceSelection),
        ),
      );
    }

    final day = widget.deps.developmentPathRepository.currentPracticeDay(path);
    final canMark = widget.deps.developmentPathRepository.canMarkToday(path);
    final promptId = _dailyPromptId();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dailyPracticeTitle),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primaryDark,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Text(
            l10n.dayOf(day, path.durationDays),
            style: GoogleFonts.merriweather(
              color: AppColors.primaryDark,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            strings.practiceTitle(path.practiceId!),
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 12),
          PatienceInfoBanner(text: l10n.practiceDailyReminder),
          const SizedBox(height: 16),
          SectionLabel(text: l10n.practiceDailyActionLabel),
          const SizedBox(height: 6),
          Text(
            strings.practiceWhatToDo(path.practiceId!),
            style: GoogleFonts.sourceSerif4(fontSize: 14, height: 1.4),
          ),
          const SizedBox(height: 20),
          SectionLabel(text: l10n.reflectionQuestionOfDay),
          const SizedBox(height: 8),
          Text(
            strings.reflectionPrompt(promptId),
            style: GoogleFonts.merriweather(
              color: AppColors.primaryDark,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _reflectionController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: l10n.reflectionHint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: l10n.optionalNoteLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          PatienceInfoBanner(text: l10n.selfReflectionSubtitle),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: canMark && !_saving ? () => _markComplete() : null,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 48),
            ),
            child:
                _saving
                    ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : Text(l10n.markPracticeDone),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed:
                canMark && !_saving
                    ? () => _markComplete(includeReflection: false)
                    : null,
            child: Text(l10n.skipReflection),
          ),
          if (_message != null) ...[
            const SizedBox(height: 12),
            Text(
              _message!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.primary),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            l10n.daysMarked(path.markedDaysCount, path.durationDays),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textMuted),
          ),
          if (DevelopmentPathDateHelper.debugAccelerationEnabled) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () {
                DevelopmentPathDateHelper.debugAdvanceDay();
                _reload();
              },
              child: Text(l10n.debugAdvanceDay),
            ),
          ],
        ],
      ),
    );
  }
}
