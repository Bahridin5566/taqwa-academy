import 'package:flutter/material.dart';
import 'package:taqwa_academy/features/development/data/development_catalog.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/features/development/presentation/screens/topic_preparing_screen.dart';
import 'package:taqwa_academy/features/development/presentation/screens/topic_study_screen.dart';
import 'package:taqwa_academy/features/learning/presentation/widgets/content_unavailable_view.dart';

/// Routes to study, preparing, or unavailable UI for a catalog topic.
class TopicDetailScreen extends StatelessWidget {
  const TopicDetailScreen({
    super.key,
    required this.deps,
    required this.topicId,
    this.onStudiedChanged,
  });

  final AppDependencies deps;
  final String topicId;
  final VoidCallback? onStudiedChanged;

  @override
  Widget build(BuildContext context) {
    final catalog = deps.topicsCatalogService;
    final entry = catalog.topicById(topicId);

    if (!catalog.hasTopicsCatalog) {
      return Scaffold(
        appBar: AppBar(),
        body: ContentUnavailableView(
          onRetry: () => Navigator.of(context).pop(),
        ),
      );
    }

    if (entry == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ContentUnavailableView(
          onRetry: () => Navigator.of(context).pop(),
        ),
      );
    }

    // Legacy Sabr: no Tajik body yet — unavailable, not Russian fallback.
    if (!catalog.hasPublishedContent(topicId) &&
        topicId == DevelopmentCatalog.goalDevelopPatience) {
      return Scaffold(
        appBar: AppBar(title: Text(entry.title)),
        body: ContentUnavailableView(
          onRetry: () => Navigator.of(context).pop(),
        ),
      );
    }

    if (catalog.hasPublishedContent(topicId)) {
      return TopicStudyScreen(
        deps: deps,
        topicId: topicId,
        onStudiedChanged: onStudiedChanged,
      );
    }

    return TopicPreparingScreen(topicTitle: entry.title);
  }
}
