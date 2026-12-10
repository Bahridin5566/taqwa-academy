/// Prayer worship periods and karaha (disliked) time windows for schedule display.
enum PrayerPeriodType {
  fajr,
  sunriseKaraha,
  solarZenithKaraha,
  dhuhr,
  asr,
  preMaghribKaraha,
  maghrib,
  isha;

  bool get isWorshipPrayer =>
      this == fajr ||
      this == dhuhr ||
      this == asr ||
      this == maghrib ||
      this == isha;

  bool get isKaraha => !isWorshipPrayer;

  /// Chronological display order for a single day.
  static const displayOrder = [
    fajr,
    sunriseKaraha,
    solarZenithKaraha,
    dhuhr,
    asr,
    preMaghribKaraha,
    maghrib,
    isha,
  ];
}
