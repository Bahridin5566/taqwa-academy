import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/features/development/data/development_catalog.dart';
import 'package:taqwa_academy/features/development/data/development_goal_repository.dart';
import 'package:taqwa_academy/features/development/domain/development_area.dart';
import 'package:taqwa_academy/features/development/domain/development_goal.dart';

void main() {
  group('DevelopmentCatalog', () {
    test('has four available goals including develop_patience', () {
      final available = DevelopmentCatalog.availableGoals;
      expect(available.length, 4);
      expect(
        available.map((g) => g.id).toList(),
        containsAll([
          DevelopmentCatalog.goalLearnPrayer,
          DevelopmentCatalog.goalImproveCharacter,
          DevelopmentCatalog.goalStartRepentance,
          DevelopmentCatalog.goalDevelopPatience,
        ]),
      );
    });

    test('learn_prayer links to prayer course resource', () {
      final goal =
          DevelopmentCatalog.goalById(DevelopmentCatalog.goalLearnPrayer)!;
      expect(goal.recommendedResourceIds, [
        DevelopmentCatalog.resourcePrayerCourse,
      ]);
      expect(goal.areaId.name, 'worship');
    });

    test('improve_character links to encyclopedia resource', () {
      final goal =
          DevelopmentCatalog.goalById(DevelopmentCatalog.goalImproveCharacter)!;
      expect(goal.recommendedResourceIds, [
        DevelopmentCatalog.resourceEncyclopedia,
      ]);
      expect(goal.areaId.name, 'character');
    });

    test('start_repentance has no resource yet', () {
      final goal =
          DevelopmentCatalog.goalById(DevelopmentCatalog.goalStartRepentance)!;
      expect(goal.recommendedResourceIds, isEmpty);
      expect(DevelopmentCatalog.goalHasMaterial(goal.id), isFalse);
    });

    test('each available goal has a 6-step path', () {
      for (final goal in DevelopmentCatalog.availableGoals) {
        final path = DevelopmentCatalog.pathForGoal(goal.id);
        expect(path.steps.length, 6);
      }
    });

    test('draft goals are not visible', () {
      final draftGoals =
          DevelopmentCatalog.goals
              .where((g) => g.status == DevelopmentGoalStatus.draft)
              .toList();
      expect(draftGoals, isNotEmpty);
      for (final goal in draftGoals) {
        expect(goal.isVisible, isFalse);
      }
    });

    test('sabr topic is under character area in encyclopedia catalog', () {
      final topic = DevelopmentCatalog.topicById(
        DevelopmentCatalog.goalDevelopPatience,
      );
      expect(topic, isNotNull);
      expect(topic!.areaId, DevelopmentAreaId.character);
      expect(topic.contentFile, 'sabr');
    });
  });

  group('DevelopmentGoalRepository', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('persists active goal and step index', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = DevelopmentGoalRepository(prefs);

      expect(repo.activeGoalId, isNull);
      await repo.setActiveGoal(DevelopmentCatalog.goalLearnPrayer);
      expect(repo.activeGoalId, DevelopmentCatalog.goalLearnPrayer);
      expect(repo.currentStepIndex, 0);

      await repo.advanceStep(6);
      expect(repo.currentStepIndex, 1);

      final repo2 = DevelopmentGoalRepository(prefs);
      expect(repo2.activeGoalId, DevelopmentCatalog.goalLearnPrayer);
      expect(repo2.currentStepIndex, 1);
    });

    test('clearActiveGoal removes saved state', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = DevelopmentGoalRepository(prefs);

      await repo.setActiveGoal(DevelopmentCatalog.goalImproveCharacter);
      await repo.clearActiveGoal();

      expect(repo.activeGoalId, isNull);
      expect(repo.currentStepIndex, 0);
    });
  });
}
