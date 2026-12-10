import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/development/presentation/development_strings.dart';

class MyScreen extends StatelessWidget {
  const MyScreen({super.key, required this.deps});

  final AppDependencies deps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final strings = DevelopmentStrings(
      l10n,
      topicsCatalog: deps.topicsCatalogService,
    );
    final studiedIds = deps.topicStudyRepository.studiedTopicIds();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          children: [
            Text(
              l10n.myTitle,
              style: GoogleFonts.merriweather(
                color: AppColors.primaryDark,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.devStudiedTopicsSection,
              style: GoogleFonts.merriweather(
                color: AppColors.primaryDark,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            if (studiedIds.isEmpty)
              Text(
                l10n.devNoStudiedTopics,
                style: GoogleFonts.sourceSerif4(
                  color: AppColors.textMuted,
                  fontSize: 15,
                  height: 1.4,
                ),
              )
            else
              ...studiedIds.map(
                (topicId) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _StudiedTopicCard(
                    title: strings.topicTitle(topicId),
                    subtitle: l10n.devTopicStudiedBadge,
                    onTap:
                        () => Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.patiencePath, arguments: topicId),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StudiedTopicCard extends StatelessWidget {
  const _StudiedTopicCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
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
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              const Icon(Icons.check_circle_outline, color: AppColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.merriweather(
                        color: AppColors.primaryDark,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: GoogleFonts.sourceSerif4(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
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
