import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/development/domain/development_area.dart';

class DevelopmentAreaCard extends StatelessWidget {
  const DevelopmentAreaCard({
    super.key,
    required this.areaId,
    required this.title,
    required this.description,
    required this.onTap,
    this.badge,
  });

  final DevelopmentAreaId areaId;
  final String title;
  final String description;
  final VoidCallback onTap;
  final String? badge;

  IconData get _icon => switch (areaId) {
    DevelopmentAreaId.faith => Icons.lightbulb_outline,
    DevelopmentAreaId.worship => Icons.mosque_outlined,
    DevelopmentAreaId.heart => Icons.favorite_outline,
    DevelopmentAreaId.character => Icons.self_improvement_outlined,
    DevelopmentAreaId.family => Icons.family_restroom_outlined,
    DevelopmentAreaId.lifeResponsibility => Icons.work_outline,
  };

  Color get _accent => switch (areaId) {
    DevelopmentAreaId.faith => const Color(0xFF5B7C4A),
    DevelopmentAreaId.worship => AppColors.primary,
    DevelopmentAreaId.heart => const Color(0xFF8B5E3C),
    DevelopmentAreaId.character => const Color(0xFF6B5B95),
    DevelopmentAreaId.family => const Color(0xFF4A7C8B),
    DevelopmentAreaId.lifeResponsibility => const Color(0xFF7A6B4F),
  };

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_icon, color: _accent, size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: GoogleFonts.merriweather(
                  color: AppColors.primaryDark,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
                maxLines: 3,
                softWrap: true,
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: GoogleFonts.sourceSerif4(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  height: 1.35,
                ),
                maxLines: 4,
                softWrap: true,
              ),
              if (badge != null) ...[
                const SizedBox(height: 4),
                Text(
                  badge!,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class YourPathCard extends StatelessWidget {
  const YourPathCard({
    super.key,
    required this.title,
    required this.chooseGoalLabel,
    required this.onChooseGoal,
    this.goalTitle,
    this.stageLabel,
    this.nextStepTitle,
    this.progressLabel,
    this.continuePathLabel,
    this.onOpenPath,
  });

  final String title;
  final String chooseGoalLabel;
  final VoidCallback onChooseGoal;
  final String? goalTitle;
  final String? stageLabel;
  final String? nextStepTitle;
  final String? progressLabel;
  final String? continuePathLabel;
  final VoidCallback? onOpenPath;

  bool get hasGoal => goalTitle != null;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: hasGoal ? onOpenPath : onChooseGoal,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.divider),
            boxShadow: const [
              BoxShadow(
                color: AppColors.cardShadow,
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.merriweather(
                  color: AppColors.primaryDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              if (!hasGoal) ...[
                Text(
                  nextStepTitle ?? '',
                  style: GoogleFonts.sourceSerif4(
                    color: AppColors.textMuted,
                    fontSize: 15,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: onChooseGoal,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(chooseGoalLabel),
                ),
              ] else ...[
                Text(
                  goalTitle!,
                  style: GoogleFonts.merriweather(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (stageLabel != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    stageLabel!,
                    style: GoogleFonts.sourceSerif4(
                      color: AppColors.primaryDark,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (nextStepTitle != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    nextStepTitle!,
                    style: GoogleFonts.sourceSerif4(
                      color: AppColors.textMuted,
                      fontSize: 14,
                      height: 1.35,
                    ),
                  ),
                ],
                if (progressLabel != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    progressLabel!,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (onOpenPath != null && continuePathLabel != null) ...[
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: onOpenPath,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(continuePathLabel!),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class TodayActionTile extends StatelessWidget {
  const TodayActionTile({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.sourceSerif4(
                        color: AppColors.primaryDark,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.sourceSerif4(
                          color: AppColors.textMuted,
                          fontSize: 13,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
