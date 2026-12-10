import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';

enum PrayerCardMode { waitingForNext, inPrayerPeriod }

class CurrentPrayerState {
  const CurrentPrayerState({
    required this.mode,
    required this.nextPrayer,
    required this.nextPrayerTime,
    this.currentPrayer,
    this.currentPrayerStart,
    this.followingPrayer,
    this.followingPrayerTime,
  });

  final PrayerCardMode mode;
  final PrayerName? currentPrayer;
  final DateTime? currentPrayerStart;
  final PrayerName nextPrayer;
  final DateTime nextPrayerTime;
  final PrayerName? followingPrayer;
  final DateTime? followingPrayerTime;

  bool get isInPrayerPeriod => mode == PrayerCardMode.inPrayerPeriod;
}
