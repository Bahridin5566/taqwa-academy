import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_location.dart';

class PrayerLocationRepository {
  PrayerLocationRepository(this._prefs);

  static const _key = 'prayer_times_location_v1';

  final SharedPreferences _prefs;

  PrayerLocation? get savedLocation {
    final raw = _prefs.getString(_key);
    if (raw == null) return null;
    return PrayerLocation.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> save(PrayerLocation location) async {
    await _prefs.setString(_key, jsonEncode(location.toJson()));
  }

  Future<void> clear() async {
    await _prefs.remove(_key);
  }
}
