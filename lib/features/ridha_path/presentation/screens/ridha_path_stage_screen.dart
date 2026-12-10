import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/theme/app_palette.dart';
import 'package:taqwa_academy/features/development/data/topics_catalog_service.dart';
import 'package:taqwa_academy/features/duas/domain/dua_detail_route_args.dart';
import 'package:taqwa_academy/features/ridha_path/data/ridha_path_catalog.dart';
import 'package:taqwa_academy/features/ridha_path/data/ridha_path_knowledge_links.dart';
import 'package:taqwa_academy/features/ridha_path/data/ridha_path_stage_content.dart';
import 'package:taqwa_academy/features/ridha_path/presentation/ridha_path_strings.dart';

/// Detail screen for one stop on the daily ridha path.
class RidhaPathStageScreen extends StatelessWidget {
  const RidhaPathStageScreen({
    super.key,
    required this.stageId,
    required this.topicsCatalog,
  });

  final String stageId;
  final TopicsCatalogService topicsCatalog;

  void _openTopic(BuildContext context, String topicId) {
    Navigator.of(context).pushNamed(AppRoutes.patiencePath, arguments: topicId);
  }

  void _openDuaCollection(
    BuildContext context, {
    required String collectionId,
    required String title,
  }) {
    Navigator.of(context).pushNamed(
      AppRoutes.duaDetail,
      arguments: DuaDetailRouteArgs(itemId: collectionId, catalogTitle: title),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final strings = RidhaPathStrings(AppLocalizations.of(context)!);
    final stage = RidhaPathCatalog.byId(stageId);
    final title = stage != null ? strings.stageTitle(stage.id) : strings.title;
    final emoji = stage?.emoji ?? '🌿';
    final languageCode = Localizations.localeOf(context).languageCode;
    final content = RidhaPathStageContentCatalog.forStage(
      stageId: stageId,
      languageCode: languageCode,
    );

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        foregroundColor: palette.primaryDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          title,
          style: GoogleFonts.merriweather(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 36),
          children: [
            Text(emoji, style: const TextStyle(fontSize: 36)),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.merriweather(
                color: palette.primaryDark,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
            if (stage != null) ...[
              const SizedBox(height: 6),
              Text(
                strings.stageCaption(stage.id),
                style: GoogleFonts.sourceSerif4(
                  color: palette.textMuted,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
            ],
            if (content == null) ...[
              const SizedBox(height: 28),
              Text(
                strings.stageComingSoon,
                style: GoogleFonts.sourceSerif4(
                  color: palette.textSubtle,
                  fontSize: 15.5,
                  height: 1.45,
                ),
              ),
            ] else ...[
              const SizedBox(height: 28),
              _SectionTitle(text: strings.sectionMainMessage),
              const SizedBox(height: 10),
              for (final paragraph in content.mainMessageParagraphs) ...[
                Text(
                  paragraph,
                  style: GoogleFonts.sourceSerif4(
                    color: palette.text,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 12),
              _SectionTitle(text: strings.sectionRememberToday),
              const SizedBox(height: 10),
              for (final item in content.rememberToday)
                _BulletLine(symbol: '✔', text: item),
              const SizedBox(height: 20),
              _SectionTitle(text: strings.sectionStrengthenKnowledge),
              const SizedBox(height: 10),
              for (var i = 0; i < content.strengthenKnowledge.length; i++)
                Builder(
                  builder: (context) {
                    final duaCollectionId =
                        RidhaPathKnowledgeLinks.duaCollectionIdFor(
                          stageId: stageId,
                          knowledgeIndex: i,
                        );
                    final topicId = RidhaPathKnowledgeLinks.topicIdFor(
                      stageId: stageId,
                      knowledgeIndex: i,
                    );
                    final isAvailable =
                        duaCollectionId != null ||
                        (topicId != null &&
                            topicsCatalog.hasPublishedContent(topicId));
                    return _KnowledgeLinkLine(
                      text: content.strengthenKnowledge[i],
                      preparingLabel: strings.materialPreparing,
                      isAvailable: isAvailable,
                      onTap:
                          isAvailable
                              ? () {
                                if (duaCollectionId != null) {
                                  _openDuaCollection(
                                    context,
                                    collectionId: duaCollectionId,
                                    title: content.strengthenKnowledge[i],
                                  );
                                } else {
                                  _openTopic(context, topicId!);
                                }
                              }
                              : null,
                    );
                  },
                ),
              const SizedBox(height: 20),
              _SectionTitle(text: strings.sectionForReflection),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                decoration: BoxDecoration(
                  color: palette.wisdomBackground.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: palette.divider.withValues(alpha: 0.7),
                  ),
                ),
                child: Text(
                  content.reflection,
                  style: GoogleFonts.sourceSerif4(
                    color: palette.text,
                    fontSize: 15.5,
                    height: 1.5,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Text(
      text,
      style: GoogleFonts.merriweather(
        color: palette.primaryDark,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.3,
      ),
    );
  }
}

class _BulletLine extends StatelessWidget {
  const _BulletLine({required this.symbol, required this.text});

  final String symbol;
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 22,
            child: Text(
              symbol,
              style: TextStyle(
                color: palette.primary,
                fontSize: 15,
                height: 1.45,
              ),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.sourceSerif4(
                color: palette.text,
                fontSize: 15.5,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KnowledgeLinkLine extends StatelessWidget {
  const _KnowledgeLinkLine({
    required this.text,
    required this.preparingLabel,
    required this.isAvailable,
    required this.onTap,
  });

  final String text;
  final String preparingLabel;
  final bool isAvailable;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 22,
                  child: Text(
                    '•',
                    style: TextStyle(
                      color: palette.primary,
                      fontSize: 15,
                      height: 1.45,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        text,
                        style: GoogleFonts.sourceSerif4(
                          color:
                              isAvailable
                                  ? palette.primaryDark
                                  : palette.textMuted,
                          fontSize: 15.5,
                          height: 1.45,
                          decoration:
                              isAvailable
                                  ? TextDecoration.underline
                                  : TextDecoration.none,
                          decorationColor: palette.primary.withValues(
                            alpha: 0.35,
                          ),
                        ),
                      ),
                      if (!isAvailable) ...[
                        const SizedBox(height: 2),
                        Text(
                          preparingLabel,
                          style: GoogleFonts.sourceSerif4(
                            color: palette.textSubtle,
                            fontSize: 13,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (isAvailable)
                  Icon(
                    Icons.chevron_right_rounded,
                    color: palette.textSubtle.withValues(alpha: 0.55),
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
