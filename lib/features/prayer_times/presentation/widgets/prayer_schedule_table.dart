import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_timezone_utils.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_period_type.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_rakaat_structure.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_time_interval.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/prayer_rakaat_display.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/prayer_times_l10n.dart';

class PrayerScheduleTable extends StatelessWidget {
  const PrayerScheduleTable({
    super.key,
    required this.intervals,
    required this.timezoneId,
    required this.l10n,
    this.highlightedType,
  });

  final List<PrayerTimeInterval> intervals;
  final String timezoneId;
  final AppLocalizations l10n;
  final PrayerPeriodType? highlightedType;

  static const _karahaBackground = Color(0xFFFFF4DD);

  @override
  Widget build(BuildContext context) {
    if (intervals.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HeaderRow(l10n: l10n),
        const SizedBox(height: 8),
        ...intervals.map(
          (interval) => _IntervalRow(
            interval: interval,
            timezoneId: timezoneId,
            l10n: l10n,
            highlighted: interval.type == highlightedType,
          ),
        ),
      ],
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: Text(
            l10n.prayerScheduleColumnPeriod,
            style: GoogleFonts.sourceSerif4(
              color: AppColors.textMuted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            l10n.prayerScheduleColumnStart,
            textAlign: TextAlign.end,
            style: GoogleFonts.sourceSerif4(
              color: AppColors.textMuted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: Text(
            l10n.prayerScheduleColumnEnd,
            textAlign: TextAlign.end,
            style: GoogleFonts.sourceSerif4(
              color: AppColors.textMuted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _IntervalRow extends StatelessWidget {
  const _IntervalRow({
    required this.interval,
    required this.timezoneId,
    required this.l10n,
    required this.highlighted,
  });

  final PrayerTimeInterval interval;
  final String timezoneId;
  final AppLocalizations l10n;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final isKaraha = interval.type.isKaraha;
    final unavailable = interval.unavailableReasonKey != null;
    final worshipName = prayerNameForPeriodType(interval.type);
    final rakaatStructure =
        worshipName == null
            ? null
            : PrayerRakaatRegistry.forPrayer(worshipName);
    final rakaatLine =
        rakaatStructure == null
            ? null
            : formatRakaatStructureShort(l10n, rakaatStructure);
    final startText =
        unavailable ? '—' : formatTimeHm(interval.startInstantUtc, timezoneId);
    final endText =
        unavailable ? '—' : formatTimeHm(interval.endInstantUtc, timezoneId);

    final background =
        highlighted
            ? AppColors.primary.withValues(alpha: 0.08)
            : isKaraha
            ? PrayerScheduleTable._karahaBackground
            : AppColors.surface;
    final borderColor =
        highlighted
            ? AppColors.primary.withValues(alpha: 0.35)
            : isKaraha
            ? AppColors.accent.withValues(alpha: 0.35)
            : AppColors.divider;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isKaraha) ...[
                Icon(
                  Icons.warning_amber_rounded,
                  size: 18,
                  color: AppColors.accent.withValues(alpha: 0.9),
                ),
                const SizedBox(width: 6),
              ],
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.prayerPeriodTitle(interval.type),
                      style: GoogleFonts.merriweather(
                        color: AppColors.primaryDark,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    if (rakaatLine != null)
                      Text(
                        rakaatLine,
                        style: GoogleFonts.sourceSerif4(
                          color: AppColors.textSubtle,
                          fontSize: 13,
                          height: 1.15,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  startText,
                  textAlign: TextAlign.end,
                  style: GoogleFonts.merriweather(
                    color: AppColors.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: Text(
                  endText,
                  textAlign: TextAlign.end,
                  style: GoogleFonts.merriweather(
                    color: AppColors.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (unavailable) ...[
            const SizedBox(height: 4),
            Text(
              l10n.prayerKarahaUnavailableForAstronomical,
              style: GoogleFonts.sourceSerif4(
                color: AppColors.textMuted,
                fontSize: 13,
              ),
            ),
          ] else ...[
            if (_isApproximateKaraha(interval)) ...[
              const SizedBox(height: 4),
              Text(
                l10n.prayerKarahaApproximateLabel,
                style: GoogleFonts.sourceSerif4(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            if (l10n.prayerPeriodDescription(interval.type) != null) ...[
              const SizedBox(height: 4),
              Text(
                l10n.prayerPeriodDescription(interval.type)!,
                style: GoogleFonts.sourceSerif4(
                  color: AppColors.textMuted,
                  fontSize: 13,
                ),
              ),
            ] else if (isKaraha && interval.isOfficial) ...[
              const SizedBox(height: 4),
              Text(
                l10n.prayerKarahaOfficialLabel,
                style: GoogleFonts.sourceSerif4(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  bool _isApproximateKaraha(PrayerTimeInterval interval) {
    return interval.type == PrayerPeriodType.sunriseKaraha ||
        interval.type == PrayerPeriodType.solarZenithKaraha ||
        (interval.type == PrayerPeriodType.preMaghribKaraha &&
            !interval.isOfficial);
  }
}
