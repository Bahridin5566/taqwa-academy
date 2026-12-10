import 'package:taqwa_academy/features/ridha_path/domain/ridha_path_stage.dart';

/// Ordered catalog of the five daily stages.
///
/// UI screens should read stages from here rather than hardcoding content,
/// so new stages, fields, and deep-links can be added in one place.
abstract final class RidhaPathCatalog {
  static const beginWithAllah = 'begin_with_allah';
  static const keepObligatory = 'keep_obligatory';
  static const liveDignified = 'live_dignified';
  static const leaveGood = 'leave_good';
  static const returnToAllah = 'return_to_allah';

  static const List<RidhaPathStage> stages = [
    RidhaPathStage(id: beginWithAllah, emoji: '🌅'),
    RidhaPathStage(id: keepObligatory, emoji: '🕌'),
    RidhaPathStage(id: liveDignified, emoji: '💼'),
    RidhaPathStage(id: leaveGood, emoji: '🌱'),
    RidhaPathStage(id: returnToAllah, emoji: '🌙'),
  ];

  static RidhaPathStage? byId(String id) {
    for (final stage in stages) {
      if (stage.id == id) return stage;
    }
    return null;
  }
}
