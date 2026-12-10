/// Source of a prayer interval (official site, cache, or astronomical fallback).
enum PrayerScheduleSource {
  officialNetwork,
  officialCache,
  astronomical,
  calculated;

  bool get isOfficial =>
      this == PrayerScheduleSource.officialNetwork ||
      this == PrayerScheduleSource.officialCache;
}
