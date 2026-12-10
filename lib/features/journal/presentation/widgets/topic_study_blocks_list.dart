import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/journal/presentation/screens/heart_journal_entry_screen.dart';
import 'package:taqwa_academy/features/learning/domain/models/learning_content.dart';
import 'package:taqwa_academy/features/learning/presentation/widgets/learning_content_block_view.dart';

class TopicStudyBlocksList extends StatelessWidget {
  const TopicStudyBlocksList({
    super.key,
    required this.deps,
    required this.topicId,
    required this.sourceTitle,
    required this.blocks,
  });

  final AppDependencies deps;
  final String topicId;
  final String sourceTitle;
  final List<LearningContentBlock> blocks;

  bool _isReflectionBlock(LearningContentBlock block) =>
      block.type == ContentBlockType.questions &&
      (block.id?.contains('reflection') ?? false);

  Future<void> _openJournalForQuestion(
    BuildContext context, {
    required LearningContentBlock block,
    required int questionIndex,
    required String questionText,
  }) async {
    final questionId = '${block.id}::$questionIndex';
    final existing = await deps.heartJournalRepository.topicEntry(
      topicId: topicId,
      questionId: questionId,
    );

    if (!context.mounted) return;
    await Navigator.of(context).pushNamed(
      AppRoutes.heartJournalEntry,
      arguments: HeartJournalEntryArgs.topic(
        topicId: topicId,
        sourceTitle: sourceTitle,
        blockId: block.id ?? 'reflection',
        questionId: questionId,
        questionText: questionText,
        existingId: existing?.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < blocks.length; i++)
          if (_isReflectionBlock(blocks[i]))
            _TopicReflectionBlock(
              block: blocks[i],
              onAnswer:
                  (questionIndex, questionText) => _openJournalForQuestion(
                    context,
                    block: blocks[i],
                    questionIndex: questionIndex,
                    questionText: questionText,
                  ),
              answerInJournalLabel: l10n.heartJournalAnswerInJournal,
            )
          else
            LearningContentBlockView(
              key: ValueKey(blocks[i].id ?? 'block_$i'),
              block: blocks[i],
              index: i,
            ),
      ],
    );
  }
}

class _TopicReflectionBlock extends StatelessWidget {
  const _TopicReflectionBlock({
    required this.block,
    required this.onAnswer,
    required this.answerInJournalLabel,
  });

  final LearningContentBlock block;
  final void Function(int questionIndex, String questionText) onAnswer;
  final String answerInJournalLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.questionsBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.psychology_alt_outlined,
                color: AppColors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  block.title ?? l10n.reviewQuestions,
                  style: GoogleFonts.merriweather(
                    color: AppColors.primaryDark,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (block.text != null && block.text!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              block.text!,
              style: GoogleFonts.sourceSerif4(
                color: AppColors.textMuted,
                fontSize: 15,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 12),
          for (var index = 0; index < block.items.length; index++) ...[
            Text(
              '• ${block.items[index]}',
              style: GoogleFonts.sourceSerif4(
                color: AppColors.primaryDark,
                fontSize: 15,
                height: 1.5,
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => onAnswer(index, block.items[index]),
                icon: const Icon(Icons.favorite_outline, size: 18),
                label: Text(answerInJournalLabel),
              ),
            ),
            if (index < block.items.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
