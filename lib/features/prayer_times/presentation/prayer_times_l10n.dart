import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_period_type.dart';

extension PrayerTimesL10n on AppLocalizations {
  String prayerName(PrayerName name) {
    return switch (name) {
      PrayerName.fajr => prayerNameFajr,
      PrayerName.sunrise => prayerNameSunrise,
      PrayerName.dhuhr => prayerNameDhuhr,
      PrayerName.asr => prayerNameAsr,
      PrayerName.maghrib => prayerNameMaghrib,
      PrayerName.isha => prayerNameIsha,
    };
  }

  String prayerPeriodTitle(PrayerPeriodType type) {
    return switch (type) {
      PrayerPeriodType.fajr => prayerNameFajr,
      PrayerPeriodType.dhuhr => prayerNameDhuhr,
      PrayerPeriodType.asr => prayerNameAsr,
      PrayerPeriodType.maghrib => prayerNameMaghrib,
      PrayerPeriodType.isha => prayerNameIsha,
      PrayerPeriodType.sunriseKaraha => prayerKarahaSunriseTitle,
      PrayerPeriodType.solarZenithKaraha => prayerKarahaZenithTitle,
      PrayerPeriodType.preMaghribKaraha => prayerKarahaBeforeMaghribTitle,
    };
  }

  String? prayerPeriodDescription(PrayerPeriodType type) {
    return switch (type) {
      PrayerPeriodType.preMaghribKaraha => prayerKarahaBeforeMaghribDescription,
      PrayerPeriodType.sunriseKaraha => prayerKarahaSunriseDescription,
      PrayerPeriodType.solarZenithKaraha => prayerKarahaZenithDescription,
      _ => null,
    };
  }

  String prayerNotificationBody(PrayerName name) {
    return prayerNotificationBodyTemplate(prayerName(name));
  }
}
