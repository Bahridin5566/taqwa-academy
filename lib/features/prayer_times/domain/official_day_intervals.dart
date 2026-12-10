/// Official HH:mm ranges for one calendar day from shuroiulamo.tj.
class OfficialDayIntervalRange {
  const OfficialDayIntervalRange({required this.start, required this.end});

  final String start;
  final String end;
}

class OfficialDayIntervals {
  const OfficialDayIntervals({
    required this.fajr,
    required this.dhuhr,
    required this.asr,
    required this.preMaghribKaraha,
    required this.maghrib,
    required this.isha,
  });

  final OfficialDayIntervalRange fajr;
  final OfficialDayIntervalRange dhuhr;
  final OfficialDayIntervalRange asr;
  final OfficialDayIntervalRange preMaghribKaraha;
  final OfficialDayIntervalRange maghrib;
  final OfficialDayIntervalRange isha;

  /// Sunrise instant matches official end of Fajr (bomdod).
  String get sunriseHm => fajr.end;

  Map<String, String> toStorageMap() => {
    'fajr_start': fajr.start,
    'fajr_end': fajr.end,
    'dhuhr_start': dhuhr.start,
    'dhuhr_end': dhuhr.end,
    'asr_start': asr.start,
    'asr_end': asr.end,
    'pre_maghrib_karaha_start': preMaghribKaraha.start,
    'pre_maghrib_karaha_end': preMaghribKaraha.end,
    'maghrib_start': maghrib.start,
    'maghrib_end': maghrib.end,
    'isha_start': isha.start,
    'isha_end': isha.end,
    'sunrise': sunriseHm,
  };

  static OfficialDayIntervals? fromStorageMap(Map<String, String> map) {
    String? req(String key) => map[key];
    final fajrStart = req('fajr_start');
    final fajrEnd = req('fajr_end') ?? req('sunrise');
    if (fajrStart == null || fajrEnd == null) return null;
    final dhuhrStart = req('dhuhr_start');
    final dhuhrEnd = req('dhuhr_end');
    final asrStart = req('asr_start');
    final asrEnd = req('asr_end');
    final preStart = req('pre_maghrib_karaha_start');
    final preEnd = req('pre_maghrib_karaha_end');
    final maghribStart = req('maghrib_start');
    final maghribEnd = req('maghrib_end');
    final ishaStart = req('isha_start');
    final ishaEnd = req('isha_end');
    if (dhuhrStart == null ||
        dhuhrEnd == null ||
        asrStart == null ||
        asrEnd == null ||
        preStart == null ||
        preEnd == null ||
        maghribStart == null ||
        maghribEnd == null ||
        ishaStart == null ||
        ishaEnd == null) {
      return null;
    }
    return OfficialDayIntervals(
      fajr: OfficialDayIntervalRange(start: fajrStart, end: fajrEnd),
      dhuhr: OfficialDayIntervalRange(start: dhuhrStart, end: dhuhrEnd),
      asr: OfficialDayIntervalRange(start: asrStart, end: asrEnd),
      preMaghribKaraha: OfficialDayIntervalRange(start: preStart, end: preEnd),
      maghrib: OfficialDayIntervalRange(start: maghribStart, end: maghribEnd),
      isha: OfficialDayIntervalRange(start: ishaStart, end: ishaEnd),
    );
  }
}
