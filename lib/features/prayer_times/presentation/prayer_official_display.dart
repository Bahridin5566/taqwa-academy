import 'package:flutter/widgets.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_region_registry.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_data_source.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_schedule_metadata.dart';

class PrayerSourceDisplay {
  const PrayerSourceDisplay({
    required this.headline,
    required this.sourceLabel,
    required this.sourceName,
    this.isFallback = false,
  });

  final String headline;
  final String sourceLabel;
  final String sourceName;
  final bool isFallback;
}

class PrayerOfficialDisplay {
  const PrayerOfficialDisplay._();

  static String sourceLabel(
    AppLocalizations l10n,
    PrayerScheduleMetadata? metadata,
  ) {
    return sourceBlock(l10n, metadata).headline;
  }

  static PrayerSourceDisplay sourceBlock(
    AppLocalizations l10n,
    PrayerScheduleMetadata? metadata,
  ) {
    if (metadata == null) {
      return PrayerSourceDisplay(
        headline: l10n.prayerSourceBlockTitleFallback,
        sourceLabel: l10n.prayerSourceLabel,
        sourceName: l10n.prayerSourceFallbackName,
        isFallback: true,
      );
    }
    return switch (metadata.source) {
      PrayerDataSource.astronomical => PrayerSourceDisplay(
        headline: l10n.prayerSourceBlockTitleFallback,
        sourceLabel: l10n.prayerSourceLabel,
        sourceName: l10n.prayerSourceFallbackName,
        isFallback: true,
      ),
      PrayerDataSource.officialNetwork || PrayerDataSource.officialCache =>
        metadata.todayUsesOfficial
            ? PrayerSourceDisplay(
              headline:
                  metadata.hasUserAdjustments
                      ? l10n.prayerSourceOfficialWithAdjustments
                      : l10n.prayerSourceBlockTitleOfficial,
              sourceLabel: l10n.prayerSourceLabel,
              sourceName: l10n.prayerSourceOfficialName,
            )
            : PrayerSourceDisplay(
              headline: l10n.prayerSourceOfficialDateUnavailable,
              sourceLabel: l10n.prayerSourceLabel,
              sourceName: l10n.prayerSourceFallbackName,
              isFallback: true,
            ),
    };
  }

  static String? regionLabel({
    required AppLocalizations l10n,
    required Locale locale,
    required PrayerScheduleMetadata? metadata,
  }) {
    if (metadata?.regionId == null) return null;
    final region = TajikistanRegionRegistry.byId(metadata!.regionId);
    if (region == null) return null;
    return l10n.prayerOfficialRegion(
      region.names.forLocale(locale.languageCode),
    );
  }

  static String? offsetLabel(
    AppLocalizations l10n,
    PrayerScheduleMetadata? metadata,
  ) {
    if (metadata == null || metadata.offsetMinutes == 0) return null;
    return l10n.prayerOfficialOffset(metadata.offsetMinutes);
  }

  static String? approximateLabel({
    required AppLocalizations l10n,
    required Locale locale,
    required PrayerScheduleMetadata? metadata,
  }) {
    if (metadata == null || !metadata.approximateRegion) return null;
    final region = TajikistanRegionRegistry.byId(metadata.regionId);
    if (region == null) return null;
    return l10n.prayerOfficialApproximateRegion(
      region.names.forLocale(locale.languageCode),
    );
  }
}
