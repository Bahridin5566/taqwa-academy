import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/development/data/development_catalog.dart';
import 'package:taqwa_academy/features/development/presentation/development_strings.dart';

class CharacterSubgoalsScreen extends StatelessWidget {
  const CharacterSubgoalsScreen({
    super.key,
    required this.deps,
    required this.onGoalChanged,
  });

  final AppDependencies deps;
  final VoidCallback onGoalChanged;

  Future<void> _selectSubgoal(BuildContext context, String goalId) async {
    await deps.developmentPathService.activateGoal(goalId);
    onGoalChanged();
    if (!context.mounted) return;
    Navigator.of(
      context,
    ).pushReplacementNamed(AppRoutes.patiencePath, arguments: goalId);
  }

  Future<void> _selectGeneralPath(BuildContext context) async {
    await deps.developmentPathService.activateGoal(
      DevelopmentCatalog.goalImproveCharacter,
    );
    onGoalChanged();
    if (!context.mounted) return;
    Navigator.of(context).pushReplacementNamed(
      AppRoutes.activePath,
      arguments: DevelopmentCatalog.goalImproveCharacter,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final strings = DevelopmentStrings(l10n);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.characterSubgoalsTitle),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primaryDark,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Text(
            l10n.characterSubgoalsSubtitle,
            style: GoogleFonts.sourceSerif4(
              color: AppColors.textMuted,
              fontSize: 15,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.specificPathsSection,
            style: GoogleFonts.merriweather(
              color: AppColors.primaryDark,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          _SubgoalCard(
            title: strings.goalTitle(DevelopmentCatalog.goalDevelopPatience),
            description: strings.goalDescription(
              DevelopmentCatalog.goalDevelopPatience,
            ),
            badge: l10n.fullPathBadge,
            onTap:
                () => _selectSubgoal(
                  context,
                  DevelopmentCatalog.goalDevelopPatience,
                ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.generalPathSection,
            style: GoogleFonts.merriweather(
              color: AppColors.primaryDark,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          _SubgoalCard(
            title: strings.goalTitle(DevelopmentCatalog.goalImproveCharacter),
            description: strings.goalDescription(
              DevelopmentCatalog.goalImproveCharacter,
            ),
            onTap: () => _selectGeneralPath(context),
          ),
        ],
      ),
    );
  }
}

class _SubgoalCard extends StatelessWidget {
  const _SubgoalCard({
    required this.title,
    required this.description,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String description;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.merriweather(
                        color: AppColors.primaryDark,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentSoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        badge!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                description,
                style: GoogleFonts.sourceSerif4(
                  color: AppColors.textMuted,
                  fontSize: 14,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
