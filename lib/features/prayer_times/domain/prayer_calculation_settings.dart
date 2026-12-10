/// Calculation settings — methodId is extensible for future methods.
class PrayerCalculationSettings {
  const PrayerCalculationSettings({
    this.methodId = 'muslimWorldLeague',
    this.hanafiAsr = true,
  });

  static const muslimWorldLeague = 'muslimWorldLeague';
  static const egyptian = 'egyptian';
  static const karachi = 'karachi';
  static const ummAlQura = 'ummAlQura';
  static const northAmerica = 'northAmerica';
  static const dubai = 'dubai';
  static const kuwait = 'kuwait';
  static const qatar = 'qatar';
  static const tehran = 'tehran';
  static const singapore = 'singapore';
  static const turkiye = 'turkiye';

  final String methodId;
  final bool hanafiAsr;

  Map<String, dynamic> toJson() => {
    'methodId': methodId,
    'hanafiAsr': hanafiAsr,
  };

  factory PrayerCalculationSettings.fromJson(Map<String, dynamic> json) {
    return PrayerCalculationSettings(
      methodId: json['methodId'] as String? ?? muslimWorldLeague,
      hanafiAsr: json['hanafiAsr'] as bool? ?? true,
    );
  }

  PrayerCalculationSettings copyWith({String? methodId, bool? hanafiAsr}) {
    return PrayerCalculationSettings(
      methodId: methodId ?? this.methodId,
      hanafiAsr: hanafiAsr ?? this.hanafiAsr,
    );
  }
}
