import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/development/data/development_catalog.dart';
import 'package:taqwa_academy/features/development/presentation/development_strings.dart';

class GoalSelectionScreen extends StatelessWidget {
  const GoalSelectionScreen({
    super.key,
    required this.deps,
    required this.onGoalSelected,
  });

  final AppDependencies deps;
  final VoidCallback onGoalSelected;

  Future<void> _selectGoal(BuildContext context, String goalId) async {
    if (goalId == DevelopmentCatalog.goalImproveCharacter) {
      if (!context.mounted) return;
      Navigator.of(context).pushNamed(AppRoutes.characterSubgoals);
      return;
    }

    if (goalId == DevelopmentCatalog.goalDevelopPatience) {
      await deps.developmentPathService.activateGoal(goalId);
      onGoalSelected();
      if (!context.mounted) return;
      Navigator.of(context).pushReplacementNamed(AppRoutes.patiencePath);
      return;
    }

    await deps.developmentPathService.activateGoal(goalId);
    onGoalSelected();
    if (!context.mounted) return;
    Navigator.of(
      context,
    ).pushReplacementNamed(AppRoutes.activePath, arguments: goalId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final strings = DevelopmentStrings(l10n);
    final activeGoalId = deps.developmentGoalRepository.activeGoalId;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.goalSelectionTitle),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primaryDark,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Text(
            l10n.goalSelectionSubtitle,
            style: GoogleFonts.sourceSerif4(
              color: AppColors.textMuted,
              fontSize: 15,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          ...DevelopmentCatalog.topLevelSelectableGoals.map((goal) {
            final hasMaterial = DevelopmentCatalog.goalHasMaterial(goal.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: () => _selectGoal(context, goal.id),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color:
                            goal.id == activeGoalId
                                ? AppColors.primary
                                : AppColors.divider,
                        width: goal.id == activeGoalId ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.goalTitle(goal.id),
                          style: GoogleFonts.merriweather(
                            color: AppColors.primaryDark,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          strings.goalDescription(goal.id),
                          style: GoogleFonts.sourceSerif4(
                            color: AppColors.textMuted,
                            fontSize: 14,
                            height: 1.35,
                          ),
                        ),
                        if (!hasMaterial) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.info_outline,
                                size: 16,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                l10n.materialPreparing,
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
