import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_data_source.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_schedule_metadata.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/prayer_official_display.dart';

class PrayerSourceInfo extends StatelessWidget {
  const PrayerSourceInfo({
    super.key,
    required this.l10n,
    required this.locale,
    required this.metadata,
    this.compact = false,
  });

  final AppLocalizations l10n;
  final Locale locale;
  final PrayerScheduleMetadata? metadata;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final block = PrayerOfficialDisplay.sourceBlock(l10n, metadata);
    final muted = GoogleFonts.sourceSerif4(
      color: AppColors.textMuted,
      fontSize: compact ? 13 : 14,
    );
    final headline = GoogleFonts.merriweather(
      color: AppColors.primaryDark,
      fontSize: compact ? 14 : 15,
      fontWeight: FontWeight.w700,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(block.headline, style: headline),
        const SizedBox(height: 4),
        Text(block.sourceLabel, style: muted),
        Text(block.sourceName, style: muted),
        if (!compact &&
            (metadata?.source == PrayerDataSource.officialNetwork ||
                metadata?.source == PrayerDataSource.officialCache) &&
            (metadata?.todayUsesOfficial ?? false)) ...[
          const SizedBox(height: 4),
          Text(l10n.prayerBaseCityDushanbe, style: muted),
          if (PrayerOfficialDisplay.regionLabel(
                l10n: l10n,
                locale: locale,
                metadata: metadata,
              ) !=
              null)
            Text(
              PrayerOfficialDisplay.regionLabel(
                l10n: l10n,
                locale: locale,
                metadata: metadata,
              )!,
              style: muted,
            ),
          if (PrayerOfficialDisplay.offsetLabel(l10n, metadata) != null)
            Text(
              PrayerOfficialDisplay.offsetLabel(l10n, metadata)!,
              style: muted,
            ),
          if (PrayerOfficialDisplay.approximateLabel(
                l10n: l10n,
                locale: locale,
                metadata: metadata,
              ) !=
              null)
            Text(
              PrayerOfficialDisplay.approximateLabel(
                l10n: l10n,
                locale: locale,
                metadata: metadata,
              )!,
              style: muted,
            ),
        ],
        if (!compact && block.isFallback)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(l10n.prayerMethodMuslimWorldLeague, style: muted),
          ),
      ],
    );
  }
}
