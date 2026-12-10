import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/features/app_update/domain/app_update_policy.dart';

/// Persists soft-prompt snooze so the dialog is not shown every launch.
class AppUpdatePrefs {
  AppUpdatePrefs(this._prefs);

  final SharedPreferences _prefs;

  static const _softSnoozeUntilKey = 'app_update_soft_snooze_until_ms';

  bool get isSoftSnoozed {
    final until = _prefs.getInt(_softSnoozeUntilKey);
    if (until == null) return false;
    return DateTime.now().millisecondsSinceEpoch < until;
  }

  Future<void> snoozeSoftPrompt({
    Duration duration = AppUpdatePolicy.softPromptCooldown,
  }) {
    final until = DateTime.now().add(duration).millisecondsSinceEpoch;
    return _prefs.setInt(_softSnoozeUntilKey, until);
  }
}
