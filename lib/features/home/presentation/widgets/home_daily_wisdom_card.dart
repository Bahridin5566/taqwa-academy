import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/theme/app_palette.dart';
import 'package:taqwa_academy/features/home/domain/home_content.dart';
import 'package:taqwa_academy/features/home/presentation/widgets/home_card_shell.dart';

class HomeDailyWisdomCard extends StatefulWidget {
  const HomeDailyWisdomCard({
    super.key,
    required this.sectionTitle,
    required this.quote,
    required this.applyLabel,
    required this.appliedMessage,
  });

  final String sectionTitle;
  final HomeDailyQuote quote;
  final String applyLabel;
  final String appliedMessage;

  @override
  State<HomeDailyWisdomCard> createState() => _HomeDailyWisdomCardState();
}

class _HomeDailyWisdomCardState extends State<HomeDailyWisdomCard> {
  bool _applied = false;

  void _onApply() {
    setState(() => _applied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.appliedMessage),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    if (widget.quote.text.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            widget.sectionTitle,
            style: GoogleFonts.merriweather(
              color: palette.primaryDark,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        HomeCardShell(
          color: palette.wisdomBackground,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '«${widget.quote.text}»',
                style: GoogleFonts.sourceSerif4(
                  color: palette.text,
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                  height: 1.45,
                ),
              ),
              if (widget.quote.source.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  widget.quote.source,
                  style: TextStyle(
                    color: palette.textMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _applied ? null : _onApply,
                icon: Icon(
                  _applied ? Icons.check_rounded : Icons.lightbulb_outline,
                  size: 20,
                ),
                label: Text(
                  widget.applyLabel,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.primary,
                  side: BorderSide(color: palette.primary.withValues(alpha: 0.35)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
