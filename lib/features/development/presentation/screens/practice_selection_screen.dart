import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/development/data/development_catalog.dart';
import 'package:taqwa_academy/features/development/presentation/development_strings.dart';

class PracticeSelectionScreen extends StatefulWidget {
  const PracticeSelectionScreen({
    super.key,
    required this.deps,
    required this.onGoalChanged,
  });

  final AppDependencies deps;
  final VoidCallback onGoalChanged;

  @override
  State<PracticeSelectionScreen> createState() =>
      _PracticeSelectionScreenState();
}

class _PracticeSelectionScreenState extends State<PracticeSelectionScreen> {
  String? _selectedId;

  Future<void> _confirm() async {
    if (_selectedId == null) return;
    final path = widget.deps.developmentPathRepository.activePath;
    if (path == null) return;

    await widget.deps.developmentPathRepository.selectPractice(
      practiceId: _selectedId!,
      durationDays: 7,
    );
    await widget.deps.developmentPathService.advanceStep();
    widget.onGoalChanged();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.dailyPractice);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final strings = DevelopmentStrings(l10n);
    final practices = widget.deps.developmentPracticeRepository
        .practicesForGoal(DevelopmentCatalog.goalDevelopPatience);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.choosePractice),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primaryDark,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Text(
            l10n.choosePracticeSubtitle,
            style: GoogleFonts.sourceSerif4(
              color: AppColors.textMuted,
              fontSize: 15,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          ...practices.map((practice) {
            final selected = _selectedId == practice.id;
            final doesNotMean = strings.practiceDoesNotMean(practice.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: () => setState(() => _selectedId = practice.id),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected ? AppColors.primary : AppColors.divider,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.practiceTitle(practice.id),
                          style: GoogleFonts.merriweather(
                            color: AppColors.primaryDark,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _PracticeDetailRow(
                          label: l10n.practiceSuitsForLabel,
                          value: strings.practiceSuitsFor(practice.id),
                        ),
                        const SizedBox(height: 8),
                        _PracticeDetailRow(
                          label: l10n.practiceWhatToDoLabel,
                          value: strings.practiceWhatToDo(practice.id),
                        ),
                        if (doesNotMean.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          _PracticeDetailRow(
                            label: l10n.practiceDoesNotMeanLabel,
                            value: doesNotMean,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _selectedId != null ? _confirm : null,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 48),
            ),
            child: Text(l10n.startSevenDayPractice),
          ),
        ],
      ),
    );
  }
}

class _PracticeDetailRow extends StatelessWidget {
  const _PracticeDetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.sourceSerif4(
            color: AppColors.textMuted,
            fontSize: 14,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}
