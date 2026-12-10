import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';

enum PrayerRakaatType { fard, sunnah, witrWajib }

class PrayerRakaatPart {
  const PrayerRakaatPart({required this.count, required this.type});

  final int count;
  final PrayerRakaatType type;
}

class PrayerRakaatStructure {
  const PrayerRakaatStructure({required this.prayer, required this.parts});

  final PrayerName prayer;
  final List<PrayerRakaatPart> parts;
}

/// Practical prayer order for [HomePrayerTimeCard] only.
///
/// Uses three user-facing categories: sunnah, fard, witrWajib.
/// Does not include muakkadah/ghayr muakkadah, nafl, or other fiqh labels.
/// Full fiqh detail belongs in separate learning content.
class PrayerRakaatRegistry {
  const PrayerRakaatRegistry._();

  static const structures = <PrayerName, PrayerRakaatStructure>{
    PrayerName.fajr: PrayerRakaatStructure(
      prayer: PrayerName.fajr,
      parts: [
        PrayerRakaatPart(count: 2, type: PrayerRakaatType.sunnah),
        PrayerRakaatPart(count: 2, type: PrayerRakaatType.fard),
      ],
    ),
    PrayerName.dhuhr: PrayerRakaatStructure(
      prayer: PrayerName.dhuhr,
      parts: [
        PrayerRakaatPart(count: 4, type: PrayerRakaatType.sunnah),
        PrayerRakaatPart(count: 4, type: PrayerRakaatType.fard),
        PrayerRakaatPart(count: 2, type: PrayerRakaatType.sunnah),
      ],
    ),
    PrayerName.asr: PrayerRakaatStructure(
      prayer: PrayerName.asr,
      parts: [PrayerRakaatPart(count: 4, type: PrayerRakaatType.fard)],
    ),
    PrayerName.maghrib: PrayerRakaatStructure(
      prayer: PrayerName.maghrib,
      parts: [
        PrayerRakaatPart(count: 3, type: PrayerRakaatType.fard),
        PrayerRakaatPart(count: 2, type: PrayerRakaatType.sunnah),
      ],
    ),
    PrayerName.isha: PrayerRakaatStructure(
      prayer: PrayerName.isha,
      parts: [
        PrayerRakaatPart(count: 4, type: PrayerRakaatType.fard),
        PrayerRakaatPart(count: 2, type: PrayerRakaatType.sunnah),
        PrayerRakaatPart(count: 3, type: PrayerRakaatType.witrWajib),
      ],
    ),
  };

  static PrayerRakaatStructure? forPrayer(PrayerName name) => structures[name];
}
