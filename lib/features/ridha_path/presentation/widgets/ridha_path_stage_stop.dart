import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/theme/app_palette.dart';
import 'package:taqwa_academy/features/ridha_path/domain/ridha_path_stage.dart';

/// One stop on the vertical daily path. Calm, tappable, no heavy card chrome.
class RidhaPathStageStop extends StatelessWidget {
  const RidhaPathStageStop({
    super.key,
    required this.stage,
    required this.title,
    required this.caption,
    required this.onTap,
  });

  final RidhaPathStage stage;
  final String title;
  final String caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 40,
                child: Text(
                  stage.emoji,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 28, height: 1.1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.merriweather(
                        color: palette.primaryDark,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      caption,
                      style: GoogleFonts.sourceSerif4(
                        color: palette.textMuted,
                        fontSize: 13.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: palette.textSubtle.withValues(alpha: 0.55),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Soft downward connector between path stops.
class RidhaPathConnector extends StatelessWidget {
  const RidhaPathConnector({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 2, bottom: 2),
      child: Text(
        '↓',
        style: TextStyle(
          color: palette.textSubtle.withValues(alpha: 0.45),
          fontSize: 16,
          height: 1,
        ),
      ),
    );
  }
}
