import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';

enum PrayerNotificationOffset {
  atTime(0),
  before5(5),
  before10(10),
  before15(15);

  const PrayerNotificationOffset(this.minutesBefore);

  final int minutesBefore;
}

class PrayerNotificationPreference {
  const PrayerNotificationPreference({
    this.enabled = true,
    this.offset = PrayerNotificationOffset.atTime,
  });

  final bool enabled;
  final PrayerNotificationOffset offset;

  Map<String, dynamic> toJson() => {'enabled': enabled, 'offset': offset.name};

  factory PrayerNotificationPreference.fromJson(Map<String, dynamic> json) {
    return PrayerNotificationPreference(
      enabled: json['enabled'] as bool? ?? true,
      offset: PrayerNotificationOffset.values.byName(
        json['offset'] as String? ?? PrayerNotificationOffset.atTime.name,
      ),
    );
  }

  PrayerNotificationPreference copyWith({
    bool? enabled,
    PrayerNotificationOffset? offset,
  }) {
    return PrayerNotificationPreference(
      enabled: enabled ?? this.enabled,
      offset: offset ?? this.offset,
    );
  }
}

class PrayerNotificationSettings {
  const PrayerNotificationSettings({
    this.masterEnabled = true,
    this.fajr = const PrayerNotificationPreference(),
    this.dhuhr = const PrayerNotificationPreference(),
    this.asr = const PrayerNotificationPreference(),
    this.maghrib = const PrayerNotificationPreference(),
    this.isha = const PrayerNotificationPreference(),
  });

  final bool masterEnabled;
  final PrayerNotificationPreference fajr;
  final PrayerNotificationPreference dhuhr;
  final PrayerNotificationPreference asr;
  final PrayerNotificationPreference maghrib;
  final PrayerNotificationPreference isha;

  PrayerNotificationPreference forPrayer(PrayerName name) {
    return switch (name) {
      PrayerName.fajr => fajr,
      PrayerName.dhuhr => dhuhr,
      PrayerName.asr => asr,
      PrayerName.maghrib => maghrib,
      PrayerName.isha => isha,
      PrayerName.sunrise => const PrayerNotificationPreference(enabled: false),
    };
  }

  Map<String, dynamic> toJson() => {
    'masterEnabled': masterEnabled,
    'fajr': fajr.toJson(),
    'dhuhr': dhuhr.toJson(),
    'asr': asr.toJson(),
    'maghrib': maghrib.toJson(),
    'isha': isha.toJson(),
  };

  factory PrayerNotificationSettings.fromJson(Map<String, dynamic> json) {
    PrayerNotificationPreference pref(String key) {
      final raw = json[key];
      if (raw is Map<String, dynamic>) {
        return PrayerNotificationPreference.fromJson(raw);
      }
      return const PrayerNotificationPreference();
    }

    return PrayerNotificationSettings(
      masterEnabled: json['masterEnabled'] as bool? ?? true,
      fajr: pref('fajr'),
      dhuhr: pref('dhuhr'),
      asr: pref('asr'),
      maghrib: pref('maghrib'),
      isha: pref('isha'),
    );
  }

  PrayerNotificationSettings copyWith({
    bool? masterEnabled,
    PrayerNotificationPreference? fajr,
    PrayerNotificationPreference? dhuhr,
    PrayerNotificationPreference? asr,
    PrayerNotificationPreference? maghrib,
    PrayerNotificationPreference? isha,
  }) {
    return PrayerNotificationSettings(
      masterEnabled: masterEnabled ?? this.masterEnabled,
      fajr: fajr ?? this.fajr,
      dhuhr: dhuhr ?? this.dhuhr,
      asr: asr ?? this.asr,
      maghrib: maghrib ?? this.maghrib,
      isha: isha ?? this.isha,
    );
  }
}
