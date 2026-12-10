import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:taqwa_academy/features/ridha_path/data/ridha_path_catalog.dart';

/// Localized copy for the ridha path hub and stage screens.
class RidhaPathStrings {
  const RidhaPathStrings(this.l10n);

  final AppLocalizations l10n;

  String get title => l10n.ridhaPathTitle;
  String get subtitle => l10n.ridhaPathSubtitle;
  String get homeTitle => l10n.ridhaPathHomeTitle;
  String get homeSlogan => l10n.ridhaPathHomeSlogan;
  String get openRoute => l10n.ridhaPathOpenRoute;
  String get stageComingSoon => l10n.ridhaPathStageComingSoon;
  String get materialPreparing => l10n.ridhaPathMaterialPreparing;
  String get sectionMainMessage => l10n.ridhaPathSectionMainMessage;
  String get sectionRememberToday => l10n.ridhaPathSectionRememberToday;
  String get sectionStrengthenKnowledge =>
      l10n.ridhaPathSectionStrengthenKnowledge;
  String get sectionForReflection => l10n.ridhaPathSectionForReflection;

  String stageTitle(String stageId) {
    switch (stageId) {
      case RidhaPathCatalog.beginWithAllah:
        return l10n.ridhaPathStageBeginWithAllahTitle;
      case RidhaPathCatalog.keepObligatory:
        return l10n.ridhaPathStageKeepObligatoryTitle;
      case RidhaPathCatalog.liveDignified:
        return l10n.ridhaPathStageLiveDignifiedTitle;
      case RidhaPathCatalog.leaveGood:
        return l10n.ridhaPathStageLeaveGoodTitle;
      case RidhaPathCatalog.returnToAllah:
        return l10n.ridhaPathStageReturnToAllahTitle;
      default:
        return stageId;
    }
  }

  String stageCaption(String stageId) {
    switch (stageId) {
      case RidhaPathCatalog.beginWithAllah:
        return l10n.ridhaPathStageBeginWithAllahCaption;
      case RidhaPathCatalog.keepObligatory:
        return l10n.ridhaPathStageKeepObligatoryCaption;
      case RidhaPathCatalog.liveDignified:
        return l10n.ridhaPathStageLiveDignifiedCaption;
      case RidhaPathCatalog.leaveGood:
        return l10n.ridhaPathStageLeaveGoodCaption;
      case RidhaPathCatalog.returnToAllah:
        return l10n.ridhaPathStageReturnToAllahCaption;
      default:
        return '';
    }
  }
}
