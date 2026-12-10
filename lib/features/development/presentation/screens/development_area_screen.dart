import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/development/domain/development_area.dart';
import 'package:taqwa_academy/features/development/domain/topic_manifest.dart';
import 'package:taqwa_academy/features/development/presentation/development_strings.dart';

class DevelopmentAreaScreen extends StatelessWidget {
  const DevelopmentAreaScreen({
    super.key,
    required this.areaId,
    required this.deps,
  });

  final DevelopmentAreaId areaId;
  final AppDependencies deps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final strings = DevelopmentStrings(l10n);
    final catalog = deps.topicsCatalogService;
    final topics = catalog.topicsForArea(areaId);
    final hasCatalog = catalog.hasTopicsCatalog;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.areaTitle(areaId)),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primaryDark,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Text(
            strings.areaDescription(areaId),
            style: GoogleFonts.sourceSerif4(
              color: AppColors.textMuted,
              fontSize: 15,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.devTopicsSection,
            style: GoogleFonts.merriweather(
              color: AppColors.primaryDark,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          if (!hasCatalog)
            Text(
              l10n.materialLocaleUnavailable,
              style: GoogleFonts.sourceSerif4(
                color: AppColors.textMuted,
                fontSize: 15,
              ),
            )
          else if (topics.isEmpty)
            Text(
              l10n.devAreaTopicsComingSoon,
              style: GoogleFonts.sourceSerif4(
                color: AppColors.textMuted,
                fontSize: 15,
              ),
            )
          else
            ...topics.map(
              (topic) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _TopicTile(
                  topic: topic,
                  hasContent: catalog.hasPublishedContent(topic.id),
                  studied: deps.topicStudyRepository.isStudied(topic.id),
                  preparingLabel: l10n.topicPreparingStatusValue,
                  studiedLabel: l10n.devTopicStudiedBadge,
                  onTap: () {
                    Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.patiencePath, arguments: topic.id);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TopicTile extends StatelessWidget {
  const _TopicTile({
    required this.topic,
    required this.hasContent,
    required this.studied,
    required this.preparingLabel,
    required this.studiedLabel,
    required this.onTap,
  });

  final TopicIndexEntry topic;
  final bool hasContent;
  final bool studied;
  final String preparingLabel;
  final String studiedLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color:
                  studied
                      ? AppColors.primary.withValues(alpha: 0.4)
                      : AppColors.divider,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  topic.title,
                  style: GoogleFonts.merriweather(
                    color: AppColors.primaryDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (!hasContent)
                _Badge(label: preparingLabel, color: AppColors.accentSoft)
              else if (studied)
                _Badge(label: studiedLabel, color: AppColors.accentSoft),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          color: AppColors.textMuted,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
