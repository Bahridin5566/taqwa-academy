import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/development/domain/self_reflection_entry.dart';
import 'package:taqwa_academy/features/development/presentation/development_strings.dart';

class SelfReflectionScreen extends StatefulWidget {
  const SelfReflectionScreen({
    super.key,
    required this.deps,
    required this.goalId,
    required this.promptIds,
    required this.onGoalChanged,
    this.advanceOnComplete = false,
    this.completePath = false,
  });

  final AppDependencies deps;
  final String goalId;
  final List<String> promptIds;
  final VoidCallback onGoalChanged;
  final bool advanceOnComplete;
  final bool completePath;

  @override
  State<SelfReflectionScreen> createState() => _SelfReflectionScreenState();
}

class _SelfReflectionScreenState extends State<SelfReflectionScreen> {
  final _controllers = <String, TextEditingController>{};
  final _existing = <String, SelfReflectionEntry?>{};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    for (final promptId in widget.promptIds) {
      final entry = widget.deps.selfReflectionRepository.byPrompt(
        widget.goalId,
        promptId,
      );
      _existing[promptId] = entry;
      _controllers[promptId] = TextEditingController(text: entry?.answer ?? '');
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save({bool popAfter = true}) async {
    for (final promptId in widget.promptIds) {
      final answer = _controllers[promptId]!.text.trim();
      if (answer.isEmpty) continue;
      await widget.deps.selfReflectionRepository.save(
        goalId: widget.goalId,
        promptId: promptId,
        answer: answer,
        existingId: _existing[promptId]?.id,
        practiceId:
            widget.deps.developmentPathRepository.activePath?.practiceId,
      );
    }

    if (widget.advanceOnComplete) {
      await widget.deps.developmentPathService.advanceStep();
    }
    widget.onGoalChanged();

    if (!mounted) return;
    if (widget.completePath) {
      Navigator.of(context).pop();
      return;
    }
    if (popAfter) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.draftSaved)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final strings = DevelopmentStrings(l10n);

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.patienceSelfAssessmentTitle),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primaryDark,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Text(
            l10n.selfReflectionSubtitle,
            style: GoogleFonts.sourceSerif4(
              color: AppColors.textMuted,
              fontSize: 15,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          ...widget.promptIds.map((promptId) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.reflectionPrompt(promptId),
                    style: GoogleFonts.merriweather(
                      color: AppColors.primaryDark,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _controllers[promptId],
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: l10n.reflectionHint,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            );
          }),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _save(popAfter: false),
                  child: Text(l10n.saveDraft),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () => _save(),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(l10n.saveReflections),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.skipQuestion),
          ),
        ],
      ),
    );
  }
}
