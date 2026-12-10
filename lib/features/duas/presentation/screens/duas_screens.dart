import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/theme/app_palette.dart';
import 'package:taqwa_academy/features/duas/domain/dua_detail_route_args.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';
import 'package:taqwa_academy/features/duas/domain/duas_time_context.dart';
import 'package:taqwa_academy/features/duas/presentation/widgets/duas_widgets.dart';
import 'package:taqwa_academy/features/home/presentation/widgets/section_content.dart';

class DuasHubScreen extends StatefulWidget {
  const DuasHubScreen({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<DuasHubScreen> createState() => _DuasHubScreenState();
}

class _DuasHubScreenState extends State<DuasHubScreen> {
  DuasCatalog? _catalog;
  DuaItemContent? _duaOfDayContent;
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final catalog = await widget.deps.duasContentService.loadCatalog();
      final contextTime = resolveDuasTimeContext(
        now: DateTime.now(),
        prayerSnapshot: widget.deps.prayerTimesService.snapshot(),
      );
      final duaOfDayId = resolveDuaOfDayItemId(
        catalog: catalog,
        context: contextTime,
      );
      DuaItemContent? content;
      if (duaOfDayId != null) {
        content = await widget.deps.duasContentService.loadItem(duaOfDayId);
      }
      if (!mounted) return;
      setState(() {
        _catalog = catalog;
        _duaOfDayContent = content;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  void _openItem(String itemId, {String? catalogTitle, String? sectionId}) {
    Navigator.of(context).pushNamed(
      AppRoutes.duaDetail,
      arguments: DuaDetailRouteArgs(
        itemId: itemId,
        catalogTitle: catalogTitle,
        sectionId: sectionId,
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _openSection(DuaCatalogSection section) {
    if (section.isFavorites) {
      Navigator.of(context).pushNamed(AppRoutes.duasFavorites).then((_) {
        if (mounted) setState(() {});
      });
      return;
    }
    Navigator.of(
      context,
    ).pushNamed(AppRoutes.duasSection, arguments: section.id);
  }

  List<DuaCatalogSection> _visibleSections(DuasCatalog catalog) {
    return catalog.sections.map((section) {
      if (!section.isFavorites) return section;
      final favIds = widget.deps.duaFavoritesRepository.ids;
      final items =
          favIds
              .map(catalog.findItem)
              .whereType<DuaCatalogItemRef>()
              .toList();
      return DuaCatalogSection(
        id: section.id,
        emoji: section.emoji,
        title: section.title,
        kind: section.kind,
        disclaimer: section.disclaimer,
        items: items,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        title: Text(l10n.sectionDuas),
        backgroundColor: palette.surface,
        foregroundColor: palette.primaryDark,
        elevation: 0,
      ),
      body:
          _loading
              ? Center(child: CircularProgressIndicator(color: palette.primary))
              : _error != null
              ? SectionEmptyState(
                icon: Icons.error_outline,
                message: l10n.contentLoadError,
              )
              : RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                  children: [
                    if (_catalog != null) ...[
                      _buildDuaOfDay(l10n),
                      const SizedBox(height: 24),
                      _buildRecommended(l10n),
                      const SizedBox(height: 24),
                      DuasSectionHeader(title: l10n.duasFullCatalog),
                      ..._visibleSections(_catalog!).map(_buildSectionCard),
                    ],
                  ],
                ),
              ),
    );
  }

  Widget _buildDuaOfDay(AppLocalizations l10n) {
    final catalog = _catalog!;
    final contextTime = resolveDuasTimeContext(
      now: DateTime.now(),
      prayerSnapshot: widget.deps.prayerTimesService.snapshot(),
    );
    final itemId = resolveDuaOfDayItemId(
      catalog: catalog,
      context: contextTime,
    );
    if (itemId == null) return const SizedBox.shrink();
    final title = catalog.titleFor(itemId);
    final preview =
        (_duaOfDayContent != null && _duaOfDayContent!.entries.isNotEmpty)
            ? _duaOfDayContent!.entries.first.translation
            : catalog.findItem(itemId)?.title ?? title;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DuasSectionHeader(title: l10n.duasOfTheDay),
        DuaHeroCard(
          label: l10n.duasOfTheDay,
          title: title,
          subtitle: preview,
          onTap: () => _openItem(itemId),
        ),
      ],
    );
  }

  Widget _buildRecommended(AppLocalizations l10n) {
    final catalog = _catalog!;
    final contextTime = resolveDuasTimeContext(
      now: DateTime.now(),
      prayerSnapshot: widget.deps.prayerTimesService.snapshot(),
    );
    final items = resolveRecommendedNow(
      catalog: catalog,
      context: contextTime,
    );
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DuasSectionHeader(title: l10n.duasRecommendedNow),
        ...items.map(
          (item) => DuaListTileCard(
            leading: Text(
              item.sectionEmoji,
              style: const TextStyle(fontSize: 22),
            ),
            title: item.title,
            subtitle: item.sectionTitle,
            onTap: () => _openItem(item.itemId),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCard(DuaCatalogSection section) {
    return DuaListTileCard(
      leading: Text(section.emoji, style: const TextStyle(fontSize: 24)),
      title: section.title,
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _openSection(section),
    );
  }
}

class DuasSectionScreen extends StatefulWidget {
  const DuasSectionScreen({
    super.key,
    required this.deps,
    required this.sectionId,
  });

  final AppDependencies deps;
  final String sectionId;

  @override
  State<DuasSectionScreen> createState() => _DuasSectionScreenState();
}

class _DuasSectionScreenState extends State<DuasSectionScreen> {
  DuaCatalogSection? _section;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final catalog = await widget.deps.duasContentService.loadCatalog();
    DuaCatalogSection? section;
    for (final candidate in catalog.sections) {
      if (candidate.id == widget.sectionId) {
        section = candidate;
        break;
      }
    }
    if (section?.isFavorites == true) {
      final favIds = widget.deps.duaFavoritesRepository.ids;
      section = DuaCatalogSection(
        id: section!.id,
        emoji: section.emoji,
        title: section.title,
        kind: section.kind,
        disclaimer: section.disclaimer,
        items:
            favIds
                .map(catalog.findItem)
                .whereType<DuaCatalogItemRef>()
                .toList(),
      );
    }
    if (!mounted) return;
    setState(() => _section = section);
  }

  void _openItem(String itemId, {String? catalogTitle, String? sectionId}) {
    Navigator.of(context).pushNamed(
      AppRoutes.duaDetail,
      arguments: DuaDetailRouteArgs(
        itemId: itemId,
        catalogTitle: catalogTitle,
        sectionId: sectionId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final section = _section;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        title: Text(section?.title ?? ''),
        backgroundColor: palette.surface,
        foregroundColor: palette.primaryDark,
        elevation: 0,
      ),
      body:
          section == null
              ? Center(
                child: CircularProgressIndicator(color: palette.primary),
              )
              : section.items.isEmpty
              ? SectionEmptyState(
                icon: Icons.favorite_border,
                message: l10n.duasFavoritesEmpty,
              )
              : ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: [
                  if (section.disclaimer != null &&
                      section.disclaimer!.isNotEmpty)
                    DuasSectionDisclaimer(text: section.disclaimer!),
                  ...section.items.map(
                    (item) => DuaListTileCard(
                      title: item.title,
                      trailing: const Icon(Icons.chevron_right),
                      onTap:
                          () => _openItem(
                            item.id,
                            catalogTitle: item.title,
                            sectionId: widget.sectionId,
                          ),
                    ),
                  ),
                ],
              ),
    );
  }
}

class DuasFavoritesScreen extends StatefulWidget {
  const DuasFavoritesScreen({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<DuasFavoritesScreen> createState() => _DuasFavoritesScreenState();
}

class _DuasFavoritesScreenState extends State<DuasFavoritesScreen> {
  DuasCatalog? _catalog;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final catalog = await widget.deps.duasContentService.loadCatalog();
    if (!mounted) return;
    setState(() => _catalog = catalog);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final catalog = _catalog;
    final favIds = widget.deps.duaFavoritesRepository.ids;
    final items =
        catalog == null
            ? <DuaCatalogItemRef>[]
            : favIds.map(catalog.findItem).whereType<DuaCatalogItemRef>().toList();

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        title: Text(l10n.duasFavorites),
        backgroundColor: palette.surface,
        foregroundColor: palette.primaryDark,
        elevation: 0,
      ),
      body:
          catalog == null
              ? Center(
                child: CircularProgressIndicator(color: palette.primary),
              )
              : items.isEmpty
              ? SectionEmptyState(
                icon: Icons.star_border,
                message: l10n.duasFavoritesEmpty,
              )
              : ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children:
                    items
                        .map(
                          (item) => DuaListTileCard(
                            title: item.title,
                            trailing: const Icon(Icons.chevron_right),
                            onTap:
                                () => Navigator.of(context).pushNamed(
                                  AppRoutes.duaDetail,
                                  arguments: DuaDetailRouteArgs(
                                    itemId: item.id,
                                    catalogTitle: item.title,
                                  ),
                                ),
                          ),
                        )
                        .toList(),
              ),
    );
  }
}

class DuaDetailScreen extends StatefulWidget {
  const DuaDetailScreen({
    super.key,
    required this.deps,
    required this.itemId,
    this.catalogTitle,
    this.sectionId,
  });

  final AppDependencies deps;
  final String itemId;
  final String? catalogTitle;
  final String? sectionId;

  @override
  State<DuaDetailScreen> createState() => _DuaDetailScreenState();
}

class _DuaDetailScreenState extends State<DuaDetailScreen> {
  DuaItemContent? _content;
  DuaItemContent? _resolvedContent;
  List<String> _collectionItemIds = const [];
  DuasCatalog? _catalog;
  String _title = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final catalog = await widget.deps.duasContentService.loadCatalog();
    final content = await widget.deps.duasContentService.loadItem(
      widget.itemId,
    );
    DuaItemContent? resolved;
    List<String> collectionItemIds = const [];

    if (content != null && content.isAvailable) {
      if (content.isReference) {
        resolved = await widget.deps.duasContentService.resolveItem(
          widget.itemId,
        );
      } else if (content.isCollection || content.isCollectionReference) {
        collectionItemIds = await widget.deps.duasContentService
            .resolveCollectionItemIds(content);
      } else {
        resolved = content;
      }
    }

    if (!mounted) return;
    setState(() {
      _catalog = catalog;
      _title =
          widget.catalogTitle ??
          catalog.titleFor(widget.itemId, sectionId: widget.sectionId);
      _content = content;
      _resolvedContent = resolved;
      _collectionItemIds = collectionItemIds;
      _loading = false;
    });
  }

  void _openItem(String itemId, {String? catalogTitle}) {
    Navigator.of(context).pushNamed(
      AppRoutes.duaDetail,
      arguments: DuaDetailRouteArgs(
        itemId: itemId,
        catalogTitle: catalogTitle,
        sectionId: widget.sectionId,
      ),
    );
  }

  Future<void> _toggleFavorite() async {
    await widget.deps.duaFavoritesRepository.toggle(widget.itemId);
    if (mounted) setState(() {});
  }

  List<Widget> _buildCollectionBody(
    BuildContext context,
    AppLocalizations l10n,
    AppPalette palette,
    DuasCatalog catalog,
  ) {
    final children = <Widget>[];

    if (_content!.sequenceRepeat != null) {
      children.addAll([
        Text(
          l10n.duasSequenceRepeatCount(_content!.sequenceRepeat!),
          style: GoogleFonts.sourceSerif4(
            color: palette.textMuted,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
      ]);
    }

    if (_content!.notes != null && _content!.notes!.isNotEmpty) {
      children.addAll([
        Text(
          _content!.notes!,
          style: GoogleFonts.sourceSerif4(
            color: palette.textSubtle,
            fontSize: 14,
            height: 1.4,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 16),
      ]);
    }

    if (_content!.contextSource != null &&
        _content!.contextSource!.isNotEmpty) {
      children.addAll([
        Text(
          _content!.contextSource!,
          style: TextStyle(
            color: palette.textMuted,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
      ]);
    }

    for (final itemId in _collectionItemIds) {
      final childTitle =
          _content!.itemTitles[itemId] ??
          catalog.titleFor(itemId, sectionId: widget.sectionId);
      children.add(
        DuaListTileCard(
          title: childTitle,
          onTap: () => _openItem(itemId, catalogTitle: childTitle),
        ),
      );
    }

    return children;
  }

  List<Widget> _buildReferenceBody(
    AppLocalizations l10n,
    AppPalette palette,
  ) {
    final display = _resolvedContent ?? _content!;
    final children = <Widget>[];

    if (display.repeat != null) {
      children.addAll([
        Text(
          l10n.duasRepeatCount(display.repeat!),
          style: GoogleFonts.sourceSerif4(
            color: palette.textMuted,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
      ]);
    }

    children.addAll(
      display.entries.map(
        (entry) => Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: _DuaEntryCard(
            entry: entry,
            palette: palette,
            l10n: l10n,
          ),
        ),
      ),
    );

    if (display.source.isNotEmpty &&
        display.entries.every((e) => e.source == null)) {
      children.addAll([
        const SizedBox(height: 4),
        Text(
          display.source,
          style: TextStyle(
            color: palette.textMuted,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ]);
    }

    if (_content!.notes != null && _content!.notes!.isNotEmpty) {
      children.addAll([
        const SizedBox(height: 12),
        Text(
          _content!.notes!,
          style: GoogleFonts.sourceSerif4(
            color: palette.textSubtle,
            fontSize: 14,
            height: 1.4,
            fontStyle: FontStyle.italic,
          ),
        ),
      ]);
    }

    if (_content!.contextSource != null &&
        _content!.contextSource!.isNotEmpty) {
      children.addAll([
        const SizedBox(height: 12),
        Text(
          _content!.contextSource!,
          style: TextStyle(
            color: palette.textMuted,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ]);
    }

    return children;
  }

  List<Widget> _buildPhysicalBody(
    AppLocalizations l10n,
    AppPalette palette,
  ) {
    final display = _content!;
    return [
      if (display.repeat != null) ...[
        Text(
          l10n.duasRepeatCount(display.repeat!),
          style: GoogleFonts.sourceSerif4(
            color: palette.textMuted,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
      ],
      ...display.entries.map(
        (entry) => Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: _DuaEntryCard(
            entry: entry,
            palette: palette,
            l10n: l10n,
          ),
        ),
      ),
      if (display.source.isNotEmpty &&
          display.entries.every((e) => e.source == null)) ...[
        const SizedBox(height: 4),
        Text(
          display.source,
          style: TextStyle(
            color: palette.textMuted,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
      if (display.notes != null &&
          display.notes!.isNotEmpty &&
          display.entries.every((e) => e.notes == null)) ...[
        const SizedBox(height: 12),
        Text(
          display.notes!,
          style: GoogleFonts.sourceSerif4(
            color: palette.textSubtle,
            fontSize: 14,
            height: 1.4,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
      if (display.relatedItemIds.isNotEmpty && _catalog != null) ...[
        const SizedBox(height: 20),
        ...display.relatedItemIds.map(
          (itemId) => DuaListTileCard(
            title: _catalog!.titleFor(itemId, sectionId: widget.sectionId),
            onTap:
                () => _openItem(
                  itemId,
                  catalogTitle: _catalog!.titleFor(
                    itemId,
                    sectionId: widget.sectionId,
                  ),
                ),
          ),
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final isFavorite = widget.deps.duaFavoritesRepository.isFavorite(
      widget.itemId,
    );

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        title: Text(_title),
        backgroundColor: palette.surface,
        foregroundColor: palette.primaryDark,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _toggleFavorite,
            icon: Icon(isFavorite ? Icons.star : Icons.star_border),
            tooltip:
                isFavorite ? l10n.duasRemoveFavorite : l10n.duasAddFavorite,
          ),
        ],
      ),
      body:
          _loading
              ? Center(child: CircularProgressIndicator(color: palette.primary))
              : _content == null || !_content!.isAvailable
              ? SectionEmptyState(
                icon: Icons.auto_awesome_outlined,
                message: l10n.duasContentPreparing,
              )
              : ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children:
                    _content!.isCollection || _content!.isCollectionReference
                    ? _buildCollectionBody(
                      context,
                      l10n,
                      palette,
                      _catalog!,
                    )
                    : _content!.isReference
                    ? _buildReferenceBody(l10n, palette)
                    : _buildPhysicalBody(l10n, palette),
              ),
    );
  }
}

class _DuaEntryCard extends StatelessWidget {
  const _DuaEntryCard({
    required this.entry,
    required this.palette,
    required this.l10n,
  });

  final DuaEntry entry;
  final AppPalette palette;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final isInstruction = entry.isInstruction;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isInstruction ? palette.surfaceElevated : palette.wisdomBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isInstruction && entry.translation.isNotEmpty) ...[
            Text(
              entry.translation,
              style: GoogleFonts.sourceSerif4(
                color: palette.text,
                fontSize: 16,
                height: 1.45,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (entry.arabic.isNotEmpty) const SizedBox(height: 10),
          ],
          if (entry.arabic.isNotEmpty)
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                entry.arabic,
                textAlign: TextAlign.right,
                style: GoogleFonts.amiri(
                  fontSize: isInstruction ? 17 : 24,
                  height: 1.7,
                  color:
                      isInstruction ? palette.textMuted : palette.primaryDark,
                ),
              ),
            ),
          if (!isInstruction && entry.translation.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              entry.translation,
              style: GoogleFonts.sourceSerif4(
                color: palette.text,
                fontSize: 16,
                height: 1.45,
              ),
            ),
          ],
          if (entry.transliteration.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              entry.transliteration,
              style: GoogleFonts.sourceSerif4(
                color: palette.textMuted,
                fontSize: 15,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
          ],
          if (entry.repeat != null) ...[
            const SizedBox(height: 10),
            Text(
              l10n.duasRepeatCount(entry.repeat!),
              style: GoogleFonts.sourceSerif4(
                color: palette.textMuted,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (entry.source != null && entry.source!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              entry.source!,
              style: TextStyle(
                color: palette.textMuted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (entry.notes != null && entry.notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              entry.notes!,
              style: GoogleFonts.sourceSerif4(
                color: palette.textSubtle,
                fontSize: 14,
                height: 1.4,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
