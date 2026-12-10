import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/theme/app_palette.dart';
import 'package:taqwa_academy/features/ridha_path/data/ridha_path_catalog.dart';
import 'package:taqwa_academy/features/ridha_path/presentation/ridha_path_strings.dart';
import 'package:taqwa_academy/features/ridha_path/presentation/widgets/ridha_path_stage_stop.dart';

/// Daily spiritual orientation: five calm stops toward Allah's pleasure.
class RidhaPathScreen extends StatelessWidget {
  const RidhaPathScreen({super.key});

  void _openStage(BuildContext context, String stageId) {
    Navigator.of(
      context,
    ).pushNamed(AppRoutes.ridhaPathStage, arguments: stageId);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final strings = RidhaPathStrings(AppLocalizations.of(context)!);
    final stages = RidhaPathCatalog.stages;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        foregroundColor: palette.primaryDark,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.title,
                      style: GoogleFonts.merriweather(
                        color: palette.primaryDark,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      strings.subtitle,
                      style: GoogleFonts.sourceSerif4(
                        color: palette.textMuted,
                        fontSize: 15.5,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 28),
                    for (var i = 0; i < stages.length; i++) ...[
                      RidhaPathStageStop(
                        stage: stages[i],
                        title: strings.stageTitle(stages[i].id),
                        caption: strings.stageCaption(stages[i].id),
                        onTap: () => _openStage(context, stages[i].id),
                      ),
                      if (i < stages.length - 1) const RidhaPathConnector(),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
