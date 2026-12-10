import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_timezone_utils.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_time_entry.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/prayer_times_l10n.dart';

class PrayerTimeRow extends StatelessWidget {
  const PrayerTimeRow({
    super.key,
    required this.entry,
    required this.timezoneId,
    required this.l10n,
    this.highlighted = false,
    this.showSunriseNote = false,
  });

  final PrayerTimeEntry entry;
  final String timezoneId;
  final AppLocalizations l10n;
  final bool highlighted;
  final bool showSunriseNote;

  @override
  Widget build(BuildContext context) {
    final name = l10n.prayerName(entry.name);
    final timeText = formatTimeHm(entry.instantUtc, timezoneId);
    final hasAdjustment = entry.adjustmentMinutes != 0;
    final hasOfficialBreakdown = entry.hasOfficialTime && hasAdjustment;
    final officialTimeText =
        hasOfficialBreakdown
            ? formatTimeHm(entry.officialInstantUtc!, timezoneId)
            : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color:
            highlighted
                ? AppColors.primary.withValues(alpha: 0.08)
                : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color:
              highlighted
                  ? AppColors.primary.withValues(alpha: 0.35)
                  : AppColors.divider,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: GoogleFonts.merriweather(
                    color: AppColors.primaryDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                timeText,
                style: GoogleFonts.merriweather(
                  color: AppColors.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (entry.name == PrayerName.sunrise && showSunriseNote) ...[
            const SizedBox(height: 4),
            Text(
              l10n.prayerSunriseNotPrayer,
              style: GoogleFonts.sourceSerif4(
                color: AppColors.textMuted,
                fontSize: 13,
              ),
            ),
          ],
          if (hasOfficialBreakdown && officialTimeText != null) ...[
            const SizedBox(height: 4),
            Text(
              l10n.prayerOfficialTimeValue(officialTimeText),
              style: GoogleFonts.sourceSerif4(
                color: AppColors.textMuted,
                fontSize: 13,
              ),
            ),
            Text(
              l10n.prayerPersonalAdjustmentValue(entry.adjustmentMinutes),
              style: GoogleFonts.sourceSerif4(
                color: AppColors.textMuted,
                fontSize: 13,
              ),
            ),
            Text(
              l10n.prayerFinalTimeValue(timeText),
              style: GoogleFonts.sourceSerif4(
                color: AppColors.textMuted,
                fontSize: 13,
              ),
            ),
          ] else if (hasAdjustment) ...[
            const SizedBox(height: 4),
            Text(
              l10n.prayerAdjustmentApplied(entry.adjustmentMinutes),
              style: GoogleFonts.sourceSerif4(
                color: AppColors.textMuted,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
