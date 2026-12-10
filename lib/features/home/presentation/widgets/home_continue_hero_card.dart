import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/theme/app_palette.dart';

class HomeContinueHeroCard extends StatelessWidget {
  const HomeContinueHeroCard({
    super.key,
    required this.sectionTitle,
    required this.title,
    required this.subtitle,
    required this.continueLabel,
    required this.onContinue,
    this.progress,
    this.icon = Icons.menu_book_outlined,
    this.emptyTitle,
    this.emptySubtitle,
    this.isEmpty = false,
    this.onStartLearning,
  });

  final String sectionTitle;
  final String title;
  final String subtitle;
  final String continueLabel;
  final VoidCallback onContinue;
  final double? progress;
  final IconData icon;
  final bool isEmpty;
  final String? emptyTitle;
  final String? emptySubtitle;
  final VoidCallback? onStartLearning;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final displayTitle = isEmpty ? (emptyTitle ?? title) : title;
    final displaySubtitle = isEmpty ? (emptySubtitle ?? subtitle) : subtitle;
    final onTap = isEmpty ? (onStartLearning ?? onContinue) : onContinue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            sectionTitle,
            style: GoogleFonts.merriweather(
              color: palette.primaryDark,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(24),
            child: Ink(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    palette.heroGradientStart,
                    palette.heroGradientEnd,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: palette.cardShadow,
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(icon, color: palette.accent, size: 26),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayTitle,
                                style: GoogleFonts.merriweather(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  height: 1.25,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                displaySubtitle,
                                style: GoogleFonts.sourceSerif4(
                                  color: Colors.white.withValues(alpha: 0.82),
                                  fontSize: 15,
                                  height: 1.35,
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (!isEmpty && progress != null && progress! > 0) ...[
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: progress!.clamp(0.0, 1.0),
                          minHeight: 5,
                          backgroundColor: Colors.white.withValues(alpha: 0.18),
                          color: palette.accent,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FilledButton(
                        onPressed: onTap,
                        style: FilledButton.styleFrom(
                          backgroundColor: palette.accent,
                          foregroundColor: palette.primaryDark,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          continueLabel,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
