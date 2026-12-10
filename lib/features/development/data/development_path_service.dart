import 'package:taqwa_academy/features/development/data/development_catalog.dart';
import 'package:taqwa_academy/features/development/data/development_goal_repository.dart';
import 'package:taqwa_academy/features/development/data/development_path_repository.dart';
import 'package:taqwa_academy/features/development/domain/active_development_path.dart';

class DevelopmentPathService {
  DevelopmentPathService({
    required DevelopmentGoalRepository goalRepository,
    required DevelopmentPathRepository pathRepository,
  }) : _goalRepository = goalRepository,
       _pathRepository = pathRepository;

  final DevelopmentGoalRepository _goalRepository;
  final DevelopmentPathRepository _pathRepository;

  ActiveDevelopmentPath? get activePath => _pathRepository.activePath;

  String? get activeGoalId => _goalRepository.activeGoalId;

  Future<void> activateGoal(String goalId) async {
    final existing = _pathRepository.activePath;
    if (existing != null && existing.isActive && existing.goalId != goalId) {
      throw StateError('Another path is already active.');
    }

    await _goalRepository.setActiveGoal(goalId);

    if (DevelopmentCatalog.isFullInteractivePath(goalId)) {
      await _pathRepository.startPath(goalId);
    }
  }

  Future<void> syncStepFromPath() async {
    final path = _pathRepository.activePath;
    if (path == null) return;
    await _goalRepository.setCurrentStepIndex(path.currentStepIndex);
  }

  Future<void> advanceStep() async {
    await _pathRepository.advanceStep();
    await syncStepFromPath();
  }

  Future<void> setStepIndex(int index) async {
    await _pathRepository.setStepIndex(index);
    await syncStepFromPath();
  }

  Future<void> pausePath() async {
    await _pathRepository.pausePath();
  }

  Future<void> resumePath() async {
    await _pathRepository.resumePath();
  }

  Future<void> resetPathWithGoal() async {
    await _pathRepository.resetPath();
    await _goalRepository.clearActiveGoal();
  }

  Future<void> completePath({String personalConclusion = ''}) async {
    await _pathRepository.completePath(personalConclusion: personalConclusion);
    await _goalRepository.clearActiveGoal();
  }

  bool hasActivePatiencePractice() {
    final path = activePath;
    return path != null &&
        path.goalId == DevelopmentCatalog.goalDevelopPatience &&
        path.isActive &&
        path.practiceId != null;
  }
}
