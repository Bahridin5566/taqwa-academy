import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/development/domain/self_reflection_entry.dart';
import 'package:taqwa_academy/features/development/presentation/development_strings.dart';
import 'package:taqwa_academy/features/development/presentation/widgets/patience_ui_widgets.dart';
import 'package:taqwa_academy/shared/presentation/widgets/managed_text_field_dialog.dart';

class MyReflectionsScreen extends StatefulWidget {
  const MyReflectionsScreen({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<MyReflectionsScreen> createState() => _MyReflectionsScreenState();
}

class _MyReflectionsScreenState extends State<MyReflectionsScreen> {
  void _reload() => setState(() {});

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day.$month.${date.year}';
  }

  String _preview(String text) {
    if (text.length <= 80) return text;
    return '${text.substring(0, 80)}…';
  }

  Future<void> _editEntry(SelfReflectionEntry entry) async {
    final l10n = AppLocalizations.of(context)!;
    final text = await ManagedTextFieldDialog.show(
      context,
      title: l10n.editReflection,
      cancelLabel: l10n.cancel,
      saveLabel: l10n.save,
      initialText: entry.answer,
      maxLines: 5,
      hintText: l10n.reflectionHint,
    );

    if (!mounted || text == null) return;
    await widget.deps.selfReflectionRepository.save(
      goalId: entry.goalId,
      promptId: entry.promptId,
      answer: text,
      existingId: entry.id,
      practiceId: entry.practiceId,
    );
    _reload();
  }

  Future<void> _deleteEntry(SelfReflectionEntry entry) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(l10n.deleteReflection),
            content: Text(l10n.deleteReflectionMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.deleteReflection),
              ),
            ],
          ),
    );
    if (!mounted || confirmed != true) return;
    await widget.deps.selfReflectionRepository.delete(entry.id);
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final strings = DevelopmentStrings(l10n);
    final entries = widget.deps.selfReflectionRepository.getAll();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myReflections),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primaryDark,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          if (entries.isEmpty)
            PatienceEmptyState(
              title: l10n.noReflectionsEmptyTitle,
              message: l10n.noReflectionsEmptyMessage,
            )
          else
            ...entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.divider),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.reflectionDateLabel(_formatDate(entry.date)),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        strings.reflectionPrompt(entry.promptId),
                        style: GoogleFonts.merriweather(
                          color: AppColors.primaryDark,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(_preview(entry.answer)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          TextButton(
                            onPressed: () => _editEntry(entry),
                            child: Text(l10n.editReflection),
                          ),
                          TextButton(
                            onPressed: () => _deleteEntry(entry),
                            child: Text(l10n.deleteReflection),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
