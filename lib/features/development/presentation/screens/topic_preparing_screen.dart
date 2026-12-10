import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';

/// Placeholder screen for topics without published content (Stage 8B).
class TopicPreparingScreen extends StatelessWidget {
  const TopicPreparingScreen({super.key, required this.topicTitle});

  final String topicTitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(topicTitle),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primaryDark,
        elevation: 0,
      ),
      body: Center(
        key: const Key('topic-preparing-view'),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.accentSoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.menu_book_outlined,
                    color: AppColors.primary,
                    size: 36,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  topicTitle,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.merriweather(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.topicPreparingLead,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.sourceSerif4(
                    fontSize: 16,
                    color: AppColors.textMuted,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.topicPreparingBody,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.sourceSerif4(
                    fontSize: 15,
                    color: AppColors.textMuted,
                    height: 1.45,
                  ),
                ),
                if (l10n.topicPreparingAutoPublish.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    l10n.topicPreparingAutoPublish,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.sourceSerif4(
                      fontSize: 15,
                      color: AppColors.textMuted,
                      height: 1.45,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${l10n.topicPreparingStatusLabel} ',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentSoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        l10n.topicPreparingStatusValue,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.topicPreparingBackToList),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
