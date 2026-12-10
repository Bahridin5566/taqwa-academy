class TajikistanDetector {
  const TajikistanDetector();

  static const tajikistanCountryNames = {
    'tajikistan',
    'тоҷикистон',
    'таджикистан',
    'tojikiston',
    'tj',
  };

  bool isTajikistan({
    required String countryName,
    String countryCode = '',
    required String timezoneId,
    required double latitude,
    required double longitude,
  }) {
    if (countryCode.toUpperCase() == 'TJ') return true;
    if (_matchesCountry(countryName)) return true;
    if (timezoneId == 'Asia/Dushanbe' && _insideBbox(latitude, longitude)) {
      return true;
    }
    return false;
  }

  bool _matchesCountry(String countryName) {
    final normalized = countryName.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    for (final name in tajikistanCountryNames) {
      if (normalized == name || normalized.contains(name)) return true;
    }
    return false;
  }

  bool _insideBbox(double lat, double lng) {
    return lat >= 36.5 && lat <= 41.5 && lng >= 67.0 && lng <= 75.5;
  }
}
