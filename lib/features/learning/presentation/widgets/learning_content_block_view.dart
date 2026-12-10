import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/learning/domain/models/learning_content.dart';
import 'package:taqwa_academy/features/learning/presentation/widgets/learning_review_questions_view.dart';

class LearningContentBlockView extends StatelessWidget {
  const LearningContentBlockView({
    super.key,
    required this.block,
    required this.index,
    this.onAddNote,
    this.compactHighlight = false,
  });

  final LearningContentBlock block;
  final int index;
  final VoidCallback? onAddNote;
  final bool compactHighlight;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return switch (block.type) {
      ContentBlockType.subtitle => _Subtitle(text: block.text ?? ''),
      ContentBlockType.quote => _Quote(text: block.text ?? ''),
      ContentBlockType.section ||
      ContentBlockType.nature ||
      ContentBlockType.why ||
      ContentBlockType.signs ||
      ContentBlockType
          .ways => _SectionTitle(text: block.title ?? block.text ?? ''),
      ContentBlockType.summary =>
        block.text == null
            ? _SectionTitle(text: block.title ?? '')
            : _Highlight(
              title: block.title ?? l10n.lessonSummary,
              text: block.text,
              items: block.items,
              background: AppColors.summaryCardBg,
              accent: AppColors.accent,
              icon: Icons.summarize_outlined,
              compact: compactHighlight,
            ),
      ContentBlockType.exercise ||
      ContentBlockType.weekly ||
      ContentBlockType.practice => _Highlight(
        title: block.title ?? l10n.practice,
        text: block.text,
        items: block.items,
        background: AppColors.exerciseBg,
        accent: AppColors.accent,
        icon: Icons.task_alt_outlined,
        compact: compactHighlight,
      ),
      ContentBlockType.questions => _Highlight(
        title: block.title ?? l10n.reviewQuestions,
        text: block.text,
        items: block.items,
        background: AppColors.questionsBg,
        accent: AppColors.mistakeCardAccent,
        icon: Icons.psychology_alt_outlined,
        compact: compactHighlight,
      ),
      ContentBlockType.reviewQuestions when block.questions.isNotEmpty =>
        LearningReviewQuestionsView(
          title: block.title ?? l10n.reviewQuestions,
          questions: block.questions,
        ),
      ContentBlockType.reviewQuestions => _Highlight(
        title: block.title ?? l10n.reviewQuestions,
        text: block.text,
        items: block.items,
        background: AppColors.questionsBg,
        accent: AppColors.mistakeCardAccent,
        icon: Icons.psychology_alt_outlined,
        compact: compactHighlight,
      ),
      ContentBlockType.fiqhHanafi => _Highlight(
        title: block.title ?? l10n.hanafiPosition,
        text: block.text,
        items: block.items,
        background: AppColors.quoteBg,
        accent: AppColors.primaryDark,
        icon: Icons.balance_outlined,
        compact: compactHighlight,
      ),
      ContentBlockType.checklist => _Highlight(
        title: block.title ?? l10n.skillsChecklist,
        text: block.text,
        items: block.items,
        background: AppColors.exerciseBg,
        accent: AppColors.accent,
        icon: Icons.checklist_rtl_outlined,
        compact: compactHighlight,
      ),
      ContentBlockType.moduleSummary => _Highlight(
        title: block.title ?? l10n.moduleRecap,
        text: block.text,
        items: block.items,
        background: AppColors.summaryCardBg,
        accent: AppColors.accent,
        icon: Icons.summarize_outlined,
        compact: compactHighlight,
      ),
      ContentBlockType.sources => const SizedBox.shrink(),
      ContentBlockType.remember => _Highlight(
        title: block.title ?? l10n.whatToRemember,
        text: block.text,
        items: block.items,
        background: AppColors.rememberBg,
        accent: AppColors.primary,
        icon: Icons.lightbulb_outline,
        compact: compactHighlight,
      ),
      ContentBlockType.lessonObjective => _Highlight(
        title: block.title ?? l10n.whatYouWillLearn,
        text: block.text,
        items: block.items,
        background: AppColors.summaryCardBg,
        accent: AppColors.primary,
        icon: Icons.flag_outlined,
        compact: compactHighlight,
      ),
      ContentBlockType.quranEvidence => _Highlight(
        title: compactHighlight ? '' : (block.title ?? l10n.quranEvidence),
        text: block.text,
        items: block.items,
        background: AppColors.quranCardBg,
        accent: AppColors.primary,
        icon: Icons.menu_book_outlined,
        compact: compactHighlight,
      ),
      ContentBlockType.hadithEvidence => _Highlight(
        title: compactHighlight ? '' : (block.title ?? l10n.hadithEvidence),
        text: block.text,
        items: block.items,
        background: AppColors.hadithCardBg,
        accent: AppColors.mistakeCardAccent,
        icon: Icons.format_quote_outlined,
        compact: compactHighlight,
      ),
      ContentBlockType.importantNote => _Highlight(
        title: block.title ?? l10n.importantNote,
        text: block.text,
        items: block.items,
        background: AppColors.summaryCardBg,
        accent: AppColors.accent,
        icon: Icons.info_outline,
        compact: compactHighlight,
      ),
      ContentBlockType.commonMistake => _Highlight(
        title: block.title ?? l10n.commonMistake,
        text: block.text,
        items: block.items,
        background: AppColors.mistakeCardBg,
        accent: AppColors.mistakeCardAccent,
        icon: Icons.warning_amber_outlined,
        compact: compactHighlight,
      ),
      ContentBlockType.list => _Items(items: block.items),
      ContentBlockType.paragraph ||
      ContentBlockType.introduction ||
      ContentBlockType
          .mainText => _Paragraph(text: block.text ?? '', onAddNote: onAddNote),
    };
  }
}

class _Subtitle extends StatelessWidget {
  const _Subtitle({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Text(
      text,
      style: GoogleFonts.merriweather(
        fontSize: 19,
        height: 1.55,
        fontStyle: FontStyle.italic,
        color: AppColors.primary,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _Paragraph extends StatelessWidget {
  const _Paragraph({required this.text, this.onAddNote});
  final String text;
  final VoidCallback? onAddNote;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.sourceSerif4(
              fontSize: 18,
              height: 1.85,
              color: AppColors.text,
            ),
          ),
        ),
        if (onAddNote != null)
          IconButton(
            tooltip: AppLocalizations.of(context)!.addNote,
            onPressed: onAddNote,
            icon: const Icon(Icons.edit_note_outlined, size: 20),
            color: AppColors.textMuted,
            visualDensity: VisualDensity.compact,
          ),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 14),
    child: Text(
      text,
      style: GoogleFonts.merriweather(
        fontSize: 22,
        height: 1.4,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryDark,
      ),
    ),
  );
}

class _Quote extends StatelessWidget {
  const _Quote({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 20),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.quranCardBg,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFC9DDD2)),
    ),
    child: Text(
      text,
      style: GoogleFonts.sourceSerif4(
        fontSize: 17,
        height: 1.8,
        color: AppColors.primaryDark,
        fontStyle: FontStyle.italic,
      ),
    ),
  );
}

class _Highlight extends StatelessWidget {
  const _Highlight({
    required this.title,
    required this.items,
    required this.background,
    required this.accent,
    required this.icon,
    this.text,
    this.compact = false,
  });

  final String title;
  final String? text;
  final List<String> items;
  final Color background;
  final Color accent;
  final IconData icon;
  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: EdgeInsets.only(bottom: compact ? 12 : 22),
    padding: EdgeInsets.all(compact ? 14 : 20),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: accent.withValues(alpha: compact ? 0.15 : 0.25),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: accent, size: compact ? 18 : 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.merriweather(
                    fontSize: compact ? 16 : 18,
                    fontWeight: FontWeight.w700,
                    color: accent,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        if (text != null && text!.isNotEmpty) ...[
          if (title.isNotEmpty) const SizedBox(height: 10),
          Text(
            text!,
            style: GoogleFonts.sourceSerif4(
              fontSize: compact ? 16 : 17,
              height: 1.75,
              color: AppColors.text,
            ),
          ),
        ],
        if (items.isNotEmpty) ...[
          const SizedBox(height: 10),
          _Items(items: items, color: accent),
        ],
      ],
    ),
  );
}

class _Items extends StatelessWidget {
  const _Items({required this.items, this.color = AppColors.text});
  final List<String> items;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Column(
      children:
          items
              .map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('• ', style: TextStyle(color: color, fontSize: 18)),
                      Expanded(
                        child: Text(
                          item,
                          style: GoogleFonts.sourceSerif4(
                            fontSize: 17,
                            height: 1.75,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
    ),
  );
}
