import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/learning/domain/models/learning_content.dart';

class LearningSourcesPanel extends StatelessWidget {
  const LearningSourcesPanel({super.key, required this.sources});

  final List<LearningContentSource> sources;

  @override
  Widget build(BuildContext context) {
    if (sources.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.menu_book_outlined, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                l10n.sourcesTitle,
                style: GoogleFonts.merriweather(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...sources.map((source) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    source.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (source.reference.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      source.reference,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  if (source.note.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(source.note, style: const TextStyle(height: 1.5)),
                  ],
                  if (source.sourceVerificationRequired)
                    Text(
                      l10n.sourceNeedsVerification,
                      style: TextStyle(
                        color: Colors.orange.shade800,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
