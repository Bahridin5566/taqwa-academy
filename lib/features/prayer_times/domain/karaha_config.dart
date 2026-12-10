/// Configurable karaha windows that require separate religious review.
abstract final class KarahaConfig {
  /// Religious review status for calculated karaha windows shown in UI.
  static const requiresReligiousReview = true;

  /// Sunrise karaha duration after official sunrise / end of Fajr.
  /// Status: requiresReligiousReview — not final for production.
  static const sunriseKarahaDurationMinutes = 20;

  /// Solar zenith (zavol) window before Dhuhr start.
  /// Status: requiresReligiousReview — not final for production.
  static const solarZenithKarahaMinutes = 5;

  /// Pre-Maghrib karaha window before Maghrib when official calendar unavailable.
  /// Hanafi sources and Tajik official tables commonly use ~20–22 minutes before
  /// sunset/Maghrib; adhan_dart has no dedicated API for this period.
  /// Status: requiresReligiousReview — approximate calculated fallback only.
  static const preMaghribKarahaMinutesBeforeMaghrib = 22;
}
