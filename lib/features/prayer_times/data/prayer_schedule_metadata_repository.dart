import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_schedule_metadata.dart';

class PrayerScheduleMetadataRepository {
  PrayerScheduleMetadataRepository(this._prefs);

  static const _key = 'prayer_schedule_metadata_v1';

  final SharedPreferences _prefs;

  PrayerScheduleMetadata? get metadata {
    final raw = _prefs.getString(_key);
    if (raw == null) return null;
    return PrayerScheduleMetadata.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  Future<void> save(PrayerScheduleMetadata metadata) async {
    await _prefs.setString(_key, jsonEncode(metadata.toJson()));
  }

  Future<void> clear() async {
    await _prefs.remove(_key);
  }
}
