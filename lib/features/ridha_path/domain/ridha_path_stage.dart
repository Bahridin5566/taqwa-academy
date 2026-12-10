/// One stop on the daily path toward Allah's pleasure.
///
/// Keep this model data-only so each stage can later gain its own screen,
/// topic links, practices, and extra content without rewriting the hub UI.
class RidhaPathStage {
  const RidhaPathStage({
    required this.id,
    required this.emoji,
    this.topicIds = const [],
    this.practiceIds = const [],
  });

  /// Stable identifier used for routing and localization lookup.
  final String id;

  /// Visual marker for the stage (part of the calm path design).
  final String emoji;

  /// Reserved for future deep-links into development topics.
  final List<String> topicIds;

  /// Reserved for future daily practices tied to this stage.
  final List<String> practiceIds;
}
