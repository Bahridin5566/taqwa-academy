import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_notification_settings.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_time_adjustments.dart';

class PrayerSettingsRepository {
  PrayerSettingsRepository(this._prefs);

  static const _calcKey = 'prayer_times_calc_settings_v1';
  static const _adjustKey = 'prayer_times_adjustments_v1';
  static const _notifKey = 'prayer_times_notifications_v1';
  static const _lastCalcKey = 'prayer_times_last_calc_v1';

  final SharedPreferences _prefs;

  PrayerCalculationSettings get calculationSettings {
    final raw = _prefs.getString(_calcKey);
    if (raw == null) return const PrayerCalculationSettings();
    return PrayerCalculationSettings.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  PrayerTimeAdjustments get adjustments {
    final raw = _prefs.getString(_adjustKey);
    if (raw == null) return const PrayerTimeAdjustments();
    return PrayerTimeAdjustments.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  PrayerNotificationSettings get notificationSettings {
    final raw = _prefs.getString(_notifKey);
    if (raw == null) return const PrayerNotificationSettings();
    return PrayerNotificationSettings.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  DateTime? get lastCalculatedAt {
    final raw = _prefs.getString(_lastCalcKey);
    if (raw == null) return null;
    return DateTime.parse(raw);
  }

  Future<void> saveCalculationSettings(
    PrayerCalculationSettings settings,
  ) async {
    await _prefs.setString(_calcKey, jsonEncode(settings.toJson()));
  }

  Future<void> saveAdjustments(PrayerTimeAdjustments adjustments) async {
    await _prefs.setString(_adjustKey, jsonEncode(adjustments.toJson()));
  }

  Future<void> saveNotificationSettings(
    PrayerNotificationSettings settings,
  ) async {
    await _prefs.setString(_notifKey, jsonEncode(settings.toJson()));
  }

  Future<void> saveLastCalculatedAt(DateTime time) async {
    await _prefs.setString(_lastCalcKey, time.toIso8601String());
  }
}
