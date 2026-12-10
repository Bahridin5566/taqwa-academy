import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/development/presentation/widgets/patience_ui_widgets.dart';

class HeartJournalEntryArgs {
  const HeartJournalEntryArgs.free({this.existingId})
    : topicId = null,
      sourceTitle = null,
      blockId = null,
      questionId = null,
      questionText = null;

  const HeartJournalEntryArgs.topic({
    required this.topicId,
    required this.sourceTitle,
    required this.blockId,
    required this.questionId,
    required this.questionText,
    this.existingId,
  }) : assert(topicId != null);

  final String? existingId;
  final String? topicId;
  final String? sourceTitle;
  final String? blockId;
  final String? questionId;
  final String? questionText;

  bool get isTopic => topicId != null;
}

class HeartJournalEntryScreen extends StatefulWidget {
  const HeartJournalEntryScreen({
    super.key,
    required this.deps,
    required this.args,
  });

  final AppDependencies deps;
  final HeartJournalEntryArgs args;

  @override
  State<HeartJournalEntryScreen> createState() =>
      _HeartJournalEntryScreenState();
}

class _HeartJournalEntryScreenState extends State<HeartJournalEntryScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _answerController;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _answerController = TextEditingController();
    _loadExisting();
  }

  Future<void> _loadExisting() async {
    final existingId = widget.args.existingId;
    if (existingId == null) {
      setState(() => _loading = false);
      return;
    }

    final existing = await widget.deps.heartJournalRepository.getById(
      existingId,
    );
    if (existing != null) {
      _titleController.text = existing.title ?? '';
      _answerController.text = existing.answer;
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final answer = _answerController.text.trim();
    if (answer.isEmpty) return;

    setState(() => _saving = true);
    final locale = widget.deps.locale.languageCode;

    if (widget.args.isTopic) {
      await widget.deps.heartJournalRepository.saveTopicReflection(
        topicId: widget.args.topicId!,
        sourceTitle: widget.args.sourceTitle!,
        blockId: widget.args.blockId!,
        questionId: widget.args.questionId!,
        questionText: widget.args.questionText!,
        answer: answer,
        locale: locale,
        existingId: widget.args.existingId,
      );
    } else {
      final titleText = _titleController.text.trim();
      await widget.deps.heartJournalRepository.saveFreeEntry(
        answer: answer,
        locale: locale,
        title: titleText.isEmpty ? null : titleText,
        existingId: widget.args.existingId,
      );
    }

    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pop(true);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.draftSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final args = widget.args;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          args.isTopic
              ? l10n.heartJournalTopicReflectionTitle
              : l10n.heartJournalFreeEntryTitle,
        ),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primaryDark,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child:
                _saving
                    ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : Text(l10n.save),
          ),
        ],
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                children: [
                  if (args.isTopic) ...[
                    Text(
                      widget.deps.heartJournalService.resolveTopicTitle(
                        topicId: args.topicId!,
                        savedTitle: args.sourceTitle,
                      ),
                      style: GoogleFonts.merriweather(
                        color: AppColors.primaryDark,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      args.questionText!,
                      style: GoogleFonts.sourceSerif4(
                        color: AppColors.textMuted,
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ] else ...[
                    TextField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: l10n.heartJournalEntryTitleHint,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextField(
                    controller: _answerController,
                    minLines: 6,
                    maxLines: 12,
                    decoration: InputDecoration(
                      hintText: l10n.heartJournalEntryHint,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  PatienceInfoBanner(text: l10n.selfReflectionSubtitle),
                ],
              ),
    );
  }
}
