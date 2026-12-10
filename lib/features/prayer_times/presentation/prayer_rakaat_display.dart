import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_period_type.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_rakaat_structure.dart';

String formatRakaatStructureShort(
  AppLocalizations l10n,
  PrayerRakaatStructure structure,
) {
  return structure.parts
      .map((part) {
        final typeLabel = switch (part.type) {
          PrayerRakaatType.fard => l10n.prayerRakaatFardShort,
          PrayerRakaatType.sunnah => l10n.prayerRakaatSunnahShort,
          PrayerRakaatType.witrWajib => l10n.prayerRakaatWitrWajib,
        };
        return '${part.count} $typeLabel';
      })
      .join(' • ');
}

PrayerName? prayerNameForPeriodType(PrayerPeriodType type) {
  return switch (type) {
    PrayerPeriodType.fajr => PrayerName.fajr,
    PrayerPeriodType.dhuhr => PrayerName.dhuhr,
    PrayerPeriodType.asr => PrayerName.asr,
    PrayerPeriodType.maghrib => PrayerName.maghrib,
    PrayerPeriodType.isha => PrayerName.isha,
    _ => null,
  };
}

PrayerName rakaatStructurePrayer({
  required PrayerName? currentPrayer,
  required PrayerName nextPrayer,
  required bool isInKaraha,
  required bool isInPrayerPeriod,
}) {
  if (isInKaraha) return nextPrayer;
  if (isInPrayerPeriod && currentPrayer != null) return currentPrayer;
  return nextPrayer;
}
