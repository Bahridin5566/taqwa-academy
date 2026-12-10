import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';

class PrayerTimeAdjustments {
  const PrayerTimeAdjustments({
    this.fajr = 0,
    this.dhuhr = 0,
    this.asr = 0,
    this.maghrib = 0,
    this.isha = 0,
  });

  static const minMinutes = -30;
  static const maxMinutes = 30;

  final int fajr;
  final int dhuhr;
  final int asr;
  final int maghrib;
  final int isha;

  int forPrayer(PrayerName name) {
    return switch (name) {
      PrayerName.fajr => fajr,
      PrayerName.dhuhr => dhuhr,
      PrayerName.asr => asr,
      PrayerName.maghrib => maghrib,
      PrayerName.isha => isha,
      PrayerName.sunrise => 0,
    };
  }

  bool get hasAny =>
      fajr != 0 || dhuhr != 0 || asr != 0 || maghrib != 0 || isha != 0;

  Map<String, dynamic> toJson() => {
    'fajr': fajr,
    'dhuhr': dhuhr,
    'asr': asr,
    'maghrib': maghrib,
    'isha': isha,
  };

  factory PrayerTimeAdjustments.fromJson(Map<String, dynamic> json) {
    return PrayerTimeAdjustments(
      fajr: json['fajr'] as int? ?? 0,
      dhuhr: json['dhuhr'] as int? ?? 0,
      asr: json['asr'] as int? ?? 0,
      maghrib: json['maghrib'] as int? ?? 0,
      isha: json['isha'] as int? ?? 0,
    );
  }

  PrayerTimeAdjustments copyWith({
    int? fajr,
    int? dhuhr,
    int? asr,
    int? maghrib,
    int? isha,
  }) {
    return PrayerTimeAdjustments(
      fajr: fajr ?? this.fajr,
      dhuhr: dhuhr ?? this.dhuhr,
      asr: asr ?? this.asr,
      maghrib: maghrib ?? this.maghrib,
      isha: isha ?? this.isha,
    );
  }

  static int clamp(int value) => value.clamp(minMinutes, maxMinutes).toInt();
}
