import 'package:shared_preferences/shared_preferences.dart';

class DevelopmentGoalRepository {
  DevelopmentGoalRepository(this._prefs);

  static const _activeGoalKey = 'development_active_goal_id';
  static const _currentStepKey = 'development_current_step_index';

  final SharedPreferences _prefs;

  String? get activeGoalId => _prefs.getString(_activeGoalKey);

  int get currentStepIndex => _prefs.getInt(_currentStepKey) ?? 0;

  Future<void> setActiveGoal(String goalId) async {
    await _prefs.setString(_activeGoalKey, goalId);
    await _prefs.setInt(_currentStepKey, 0);
  }

  Future<void> clearActiveGoal() async {
    await _prefs.remove(_activeGoalKey);
    await _prefs.remove(_currentStepKey);
  }

  Future<void> setCurrentStepIndex(int index) async {
    await _prefs.setInt(_currentStepKey, index);
  }

  Future<void> advanceStep(int maxSteps) async {
    final next = currentStepIndex + 1;
    if (next < maxSteps) {
      await setCurrentStepIndex(next);
    }
  }
}
