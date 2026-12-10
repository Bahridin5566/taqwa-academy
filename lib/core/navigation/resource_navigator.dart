import 'package:flutter/material.dart';
import 'package:taqwa_academy/core/catalog/learning_resource.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';

/// Maps catalog resources to routes inside the Learning navigator.
class ResourceNavigator {
  ResourceNavigator({
    required GlobalKey<NavigatorState> learningNavigatorKey,
    required void Function() onSwitchToLearningTab,
  }) : _learningNavigatorKey = learningNavigatorKey,
       _onSwitchToLearningTab = onSwitchToLearningTab;

  final GlobalKey<NavigatorState> _learningNavigatorKey;
  final void Function() _onSwitchToLearningTab;

  void open(LearningResource resource) {
    if (!resource.isAvailable) return;
    openResource(resource.id);
  }

  void openResource(String resourceId) {
    _onSwitchToLearningTab();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _learningNavigatorKey.currentState?.pushNamed(
        AppRoutes.resourceContents,
        arguments: resourceId,
      );
    });
  }

  void openPosition({required String resourceId, required String positionId}) {
    _onSwitchToLearningTab();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _learningNavigatorKey.currentState?.pushNamed(
        AppRoutes.learningContent,
        arguments: LearningPositionRouteArgs(
          resourceId: resourceId,
          positionId: positionId,
        ),
      );
    });
  }
}

class LearningPositionRouteArgs {
  const LearningPositionRouteArgs({
    required this.resourceId,
    required this.positionId,
  });

  final String resourceId;
  final String positionId;
}
