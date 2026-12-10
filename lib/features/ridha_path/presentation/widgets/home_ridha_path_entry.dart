import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/theme/app_palette.dart';
import 'package:taqwa_academy/features/ridha_path/data/ridha_path_catalog.dart';

/// Compact home entry that opens the daily ridha path hub.
///
/// Intentionally light: no elevation, no busy chrome — just a calm reminder.
class HomeRidhaPathEntry extends StatelessWidget {
  const HomeRidhaPathEntry({
    super.key,
    required this.title,
    required this.subtitle,
    required this.openLabel,
    required this.onOpen,
  });

  final String title;
  final String subtitle;
  final String openLabel;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final pathPreview = RidhaPathCatalog.stages
        .map((s) => s.emoji)
        .join('  →  ');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          decoration: BoxDecoration(
            color: palette.wisdomBackground.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.divider.withValues(alpha: 0.7)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.merriweather(
                  color: palette.primaryDark,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.sourceSerif4(
                  color: palette.textMuted,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                pathPreview,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: palette.textSubtle,
                  fontSize: 15,
                  height: 1.2,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                openLabel,
                textAlign: TextAlign.center,
                style: GoogleFonts.sourceSerif4(
                  color: palette.primary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
