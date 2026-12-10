import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/development/data/development_catalog.dart';
import 'package:taqwa_academy/features/development/domain/development_area.dart';
import 'package:taqwa_academy/features/development/presentation/development_strings.dart';
import 'package:taqwa_academy/features/development/presentation/widgets/development_widgets.dart';

/// Encyclopedia catalog of Islamic personal development topics.
class DevelopmentScreen extends StatelessWidget {
  const DevelopmentScreen({
    super.key,
    required this.deps,
    required this.onStudiedChanged,
  });

  final AppDependencies deps;
  final VoidCallback onStudiedChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final strings = DevelopmentStrings(l10n);
    final studiedCount = deps.topicStudyRepository.studiedTopicIds().length;
    final totalTopics = deps.topicsCatalogService.topicCount;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          children: [
            Text(
              l10n.topicsTitle,
              style: GoogleFonts.merriweather(
                color: AppColors.primaryDark,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.developmentEncyclopediaSubtitle,
              style: GoogleFonts.sourceSerif4(
                color: AppColors.textMuted,
                fontSize: 15,
                height: 1.4,
              ),
            ),
            if (totalTopics > 0) ...[
              const SizedBox(height: 12),
              Text(
                l10n.devTopicsStudiedProgress(studiedCount, totalTopics),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 20),
            Text(
              l10n.developmentAreasTitle,
              style: GoogleFonts.merriweather(
                color: AppColors.primaryDark,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            _AreaGrid(
              strings: strings,
              deps: deps,
              onAreaTap:
                  (areaId) => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.developmentArea, arguments: areaId),
            ),
          ],
        ),
      ),
    );
  }
}

class _AreaGrid extends StatelessWidget {
  const _AreaGrid({
    required this.strings,
    required this.deps,
    required this.onAreaTap,
  });

  final DevelopmentStrings strings;
  final AppDependencies deps;
  final void Function(DevelopmentAreaId areaId) onAreaTap;

  @override
  Widget build(BuildContext context) {
    final areas = DevelopmentCatalog.visibleAreas.toList();
    const gap = 10.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - gap) / 2;
        final rows = <Widget>[];

        for (var i = 0; i < areas.length; i += 2) {
          final pair = areas.sublist(
            i,
            i + 2 > areas.length ? areas.length : i + 2,
          );
          rows.add(
            Padding(
              padding: const EdgeInsets.only(bottom: gap),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var j = 0; j < pair.length; j++) ...[
                      if (j > 0) const SizedBox(width: gap),
                      Expanded(
                        child: DevelopmentAreaCard(
                          areaId: pair[j].id,
                          title: strings.areaTitle(pair[j].id),
                          description: strings.areaDescription(pair[j].id),
                          badge:
                              deps.topicsCatalogService
                                      .topicsForArea(pair[j].id)
                                      .isNotEmpty
                                  ? strings.areaTopicCount(
                                    deps.topicsCatalogService
                                        .topicsForArea(pair[j].id)
                                        .length,
                                  )
                                  : null,
                          onTap: () => onAreaTap(pair[j].id),
                        ),
                      ),
                    ],
                    if (pair.length == 1)
                      Expanded(child: SizedBox(width: cardWidth)),
                  ],
                ),
              ),
            ),
          );
        }

        return Column(children: rows);
      },
    );
  }
}
