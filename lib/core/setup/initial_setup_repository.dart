import 'package:shared_preferences/shared_preferences.dart';

/// Persists first-run flags.
///
/// - [completedKey] is the legacy flag from the removed blocking onboarding.
///   It is still read to avoid re-prompting migrated users.
/// - [locationPromptKey] records that the first-run location prompt has been
///   resolved (the user detected, chose manually, or dismissed it), so it is
///   not shown again on every launch.
class InitialSetupRepository {
  InitialSetupRepository(this._prefs);

  static const completedKey = 'initial_setup_completed';
  static const locationPromptKey = 'first_run_location_prompt_resolved';

  final SharedPreferences _prefs;

  bool get isCompleted => _prefs.getBool(completedKey) ?? false;

  Future<void> markCompleted() async {
    await _prefs.setBool(completedKey, true);
  }

  bool get locationPromptResolved => _prefs.getBool(locationPromptKey) ?? false;

  Future<void> markLocationPromptResolved() async {
    await _prefs.setBool(locationPromptKey, true);
  }
}
