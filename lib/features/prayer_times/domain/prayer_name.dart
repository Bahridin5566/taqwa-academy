/// Canonical internal IDs for prayer times (stable across locales).
enum PrayerName {
  fajr('fajr'),
  sunrise('sunrise'),
  dhuhr('dhuhr'),
  asr('asr'),
  maghrib('maghrib'),
  isha('isha');

  const PrayerName(this.id);

  final String id;

  /// Five daily worship prayers (excludes sunrise).
  static const worshipPrayers = [fajr, dhuhr, asr, maghrib, isha];

  static const displayOrder = [fajr, sunrise, dhuhr, asr, maghrib, isha];

  static PrayerName? fromId(String id) {
    for (final name in PrayerName.values) {
      if (name.id == id) return name;
    }
    return null;
  }

  bool get isWorshipPrayer => this != PrayerName.sunrise;
}
