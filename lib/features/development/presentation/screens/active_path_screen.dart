import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/catalog/learning_catalog.dart';
import 'package:taqwa_academy/core/navigation/resource_navigator.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/development/data/development_catalog.dart';
import 'package:taqwa_academy/features/development/domain/development_path.dart';
import 'package:taqwa_academy/features/development/presentation/development_strings.dart';

class ActivePathScreen extends StatefulWidget {
  const ActivePathScreen({
    super.key,
    required this.deps,
    required this.goalId,
    required this.resourceNavigator,
    required this.onGoalChanged,
  });

  final AppDependencies deps;
  final String goalId;
  final ResourceNavigator resourceNavigator;
  final VoidCallback onGoalChanged;

  @override
  State<ActivePathScreen> createState() => _ActivePathScreenState();
}

class _ActivePathScreenState extends State<ActivePathScreen> {
  late int _stepIndex;

  @override
  void initState() {
    super.initState();
    _stepIndex = widget.deps.developmentGoalRepository.currentStepIndex;
  }

  DevelopmentPath get _path => DevelopmentCatalog.pathForGoal(widget.goalId);

  bool get _hasMaterial => DevelopmentCatalog.goalHasMaterial(widget.goalId);

  Future<void> _openResource(String resourceId) async {
    final resource = LearningCatalog.findById(resourceId);
    if (resource != null && resource.isAvailable) {
      widget.resourceNavigator.open(resource);
    }
  }

  Future<void> _markStepComplete() async {
    final repo = widget.deps.developmentGoalRepository;
    await repo.advanceStep(_path.steps.length);
    widget.onGoalChanged();
    if (!mounted) return;
    setState(() {
      _stepIndex = repo.currentStepIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final strings = DevelopmentStrings(l10n);
    final goal = DevelopmentCatalog.goalById(widget.goalId);
    final steps = _path.steps;

    if (goal == null || steps.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.activePathTitle)),
        body: Center(child: Text(l10n.materialPreparing)),
      );
    }

    final currentStep =
        _stepIndex < steps.length ? steps[_stepIndex] : steps.last;
    final isLastStep = _stepIndex >= steps.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.activePathTitle),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primaryDark,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Text(
            strings.goalTitle(goal.id),
            style: GoogleFonts.merriweather(
              color: AppColors.primaryDark,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            strings.goalDescription(goal.id),
            style: GoogleFonts.sourceSerif4(
              color: AppColors.textMuted,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 20),
          if (!_hasMaterial)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _MaterialPreparingCard(
                title: l10n.materialPreparing,
                description: l10n.materialPreparingDesc,
              ),
            ),
          Text(
            l10n.stepOf(_stepIndex + 1, steps.length),
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ...steps.asMap().entries.map((entry) {
            final index = entry.key;
            final step = entry.value;
            final isCurrent = index == _stepIndex;
            final isDone = index < _stepIndex;

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _PathStepTile(
                stepNumber: index + 1,
                typeLabel: strings.stepTypeLabel(step.type),
                title: strings.pathStepTitle(step.id),
                description: strings.pathStepDescription(step.id),
                isCurrent: isCurrent,
                isDone: isDone,
              ),
            );
          }),
          const SizedBox(height: 16),
          if (_hasMaterial && currentStep.resourceId != null)
            FilledButton.icon(
              onPressed: () => _openResource(currentStep.resourceId!),
              icon: const Icon(Icons.open_in_new),
              label: Text(l10n.openResource),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          const SizedBox(height: 10),
          if (!isLastStep)
            OutlinedButton(
              onPressed: _markStepComplete,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                minimumSize: const Size(double.infinity, 48),
              ),
              child: Text(l10n.marked),
            ),
        ],
      ),
    );
  }
}

class _PathStepTile extends StatelessWidget {
  const _PathStepTile({
    required this.stepNumber,
    required this.typeLabel,
    required this.title,
    required this.description,
    required this.isCurrent,
    required this.isDone,
  });

  final int stepNumber;
  final String typeLabel;
  final String title;
  final String description;
  final bool isCurrent;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:
            isCurrent
                ? AppColors.accentSoft.withValues(alpha: 0.4)
                : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCurrent ? AppColors.primary : AppColors.divider,
          width: isCurrent ? 1.5 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color:
                  isDone
                      ? AppColors.primary
                      : isCurrent
                      ? AppColors.primary.withValues(alpha: 0.15)
                      : AppColors.divider,
              shape: BoxShape.circle,
            ),
            child: Center(
              child:
                  isDone
                      ? const Icon(Icons.check, color: Colors.white, size: 16)
                      : Text(
                        '$stepNumber',
                        style: TextStyle(
                          color:
                              isCurrent
                                  ? AppColors.primary
                                  : AppColors.textMuted,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  typeLabel,
                  style: TextStyle(
                    color: isCurrent ? AppColors.primary : AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: GoogleFonts.merriweather(
                    color: AppColors.primaryDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: GoogleFonts.sourceSerif4(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MaterialPreparingCard extends StatelessWidget {
  const _MaterialPreparingCard({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.accentSoft.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.hourglass_empty_outlined,
            color: AppColors.primary,
            size: 40,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: GoogleFonts.merriweather(
              color: AppColors.primaryDark,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: GoogleFonts.sourceSerif4(
              color: AppColors.textMuted,
              fontSize: 14,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
