import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/learning/domain/models/learning_content.dart';

class LearningReviewQuestionsView extends StatefulWidget {
  const LearningReviewQuestionsView({
    super.key,
    required this.title,
    required this.questions,
  });

  final String title;
  final List<LearningReviewQuestion> questions;

  @override
  State<LearningReviewQuestionsView> createState() =>
      _LearningReviewQuestionsViewState();
}

class _LearningReviewQuestionsViewState
    extends State<LearningReviewQuestionsView> {
  final Map<String, Set<String>> _selected = {};
  final Map<String, bool?> _results = {};
  final Map<String, bool> _revealed = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.questionsBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF355C9A).withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.psychology_alt_outlined,
                color: Color(0xFF355C9A),
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.title,
                  style: GoogleFonts.merriweather(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF355C9A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...List.generate(widget.questions.length, (index) {
            final question = widget.questions[index];
            return Padding(
              padding: EdgeInsets.only(
                bottom: index == widget.questions.length - 1 ? 0 : 18,
              ),
              child: _QuestionCard(
                index: index + 1,
                question: question,
                selected: _selected[question.id] ?? {},
                result: _results[question.id],
                revealed: _revealed[question.id] ?? false,
                onToggle: (value) {
                  setState(() {
                    final current = _selected.putIfAbsent(
                      question.id,
                      () => {},
                    );
                    if (question.type == 'multiple') {
                      if (current.contains(value)) {
                        current.remove(value);
                      } else {
                        current.add(value);
                      }
                    } else {
                      current
                        ..clear()
                        ..add(value);
                    }
                    _results[question.id] = null;
                    _revealed[question.id] = false;
                  });
                },
                onCheck: () {
                  setState(() {
                    _results[question.id] = _evaluate(question);
                  });
                },
                onReveal: () {
                  setState(() => _revealed[question.id] = true);
                },
                l10n: l10n,
              ),
            );
          }),
        ],
      ),
    );
  }

  bool _evaluate(LearningReviewQuestion question) {
    final selected = _selected[question.id] ?? {};
    return switch (question.type) {
      'multiple' => _setEquals(selected, question.answers.toSet()),
      'matching' => _setEquals(selected, question.answers.toSet()),
      _ => selected.length == 1 && selected.first == question.answer,
    };
  }

  bool _setEquals(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.index,
    required this.question,
    required this.selected,
    required this.result,
    required this.revealed,
    required this.onToggle,
    required this.onCheck,
    required this.onReveal,
    required this.l10n,
  });

  final int index;
  final LearningReviewQuestion question;
  final Set<String> selected;
  final bool? result;
  final bool revealed;
  final ValueChanged<String> onToggle;
  final VoidCallback onCheck;
  final VoidCallback onReveal;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final isMatching = question.type == 'matching';
    final isMultiple = question.type == 'multiple';
    final canCheck = selected.isNotEmpty && !isMatching;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$index. ${question.question}',
            style: GoogleFonts.sourceSerif4(
              fontSize: 16,
              height: 1.5,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 10),
          if (isMatching) ...[
            ...question.options.map(
              (option) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('• $option', style: const TextStyle(height: 1.5)),
              ),
            ),
            const SizedBox(height: 8),
            if (!revealed)
              OutlinedButton(onPressed: onReveal, child: Text(l10n.showAnswer))
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.correctAnswer,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    ...question.answers.map(
                      (answer) => Text(
                        '• $answer',
                        style: const TextStyle(height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
          ] else ...[
            ...question.options.map(
              (option) =>
                  isMultiple
                      ? CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: selected.contains(option),
                        onChanged: (_) => onToggle(option),
                        title: Text(option),
                      )
                      : RadioListTile<String>(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        value: option,
                        groupValue: selected.isEmpty ? null : selected.first,
                        onChanged: (_) => onToggle(option),
                        title: Text(option),
                      ),
            ),
            const SizedBox(height: 6),
            OutlinedButton(
              onPressed: canCheck ? onCheck : null,
              child: Text(l10n.checkAnswer),
            ),
            if (result != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    result! ? Icons.check_circle : Icons.cancel,
                    color: result! ? AppColors.primary : Colors.red.shade700,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    result! ? l10n.correctAnswer : l10n.incorrectAnswer,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: result! ? AppColors.primary : Colors.red.shade700,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}
