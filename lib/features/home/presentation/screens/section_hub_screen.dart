import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:taqwa_academy/core/catalog/app_section.dart';
import 'package:taqwa_academy/core/catalog/learning_catalog.dart';
import 'package:taqwa_academy/core/catalog/learning_resource.dart';
import 'package:taqwa_academy/core/navigation/resource_navigator.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/learning/data/learning_content_service.dart';
import 'package:taqwa_academy/features/home/presentation/widgets/section_content.dart';

/// Universal hub for a home section. Opens materials via Learning navigator.
class SectionHubScreen extends StatefulWidget {
  const SectionHubScreen({
    super.key,
    required this.section,
    required this.resourceNavigator,
    required this.contentService,
  });

  final AppSection section;
  final ResourceNavigator resourceNavigator;
  final LearningContentService contentService;

  @override
  State<SectionHubScreen> createState() => _SectionHubScreenState();
}

class _SectionHubScreenState extends State<SectionHubScreen> {
  List<LearningResource> _resources = [];
  Object? _error;
  Locale? _loadedLocale;
  int _loadGeneration = 0;

  AppSection get section => widget.section;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (_loadedLocale != locale) {
      _loadedLocale = locale;
      _load();
    }
  }

  Future<void> _load() async {
    final generation = ++_loadGeneration;
    final loaded = <LearningResource>[];
    for (final catalogResource in LearningCatalog.visibleBySection(section)) {
      try {
        loaded.add(await widget.contentService.getResource(catalogResource.id));
      } catch (_) {
        // Skip materials unavailable in the selected language.
      }
    }
    if (!mounted || generation != _loadGeneration) return;
    setState(() {
      _resources = loaded;
      _error = null;
    });
  }

  String _title(AppLocalizations l10n) => switch (section) {
    AppSection.character => l10n.sectionCharacter,
    AppSection.worship => l10n.sectionWorship,
    AppSection.duas => l10n.sectionDuas,
    AppSection.tools => l10n.sectionTools,
  };

  String _description(AppLocalizations l10n) => switch (section) {
    AppSection.character => l10n.sectionCharacterIntro,
    AppSection.worship => l10n.sectionWorshipIntro,
    AppSection.duas => l10n.sectionDuasIntro,
    AppSection.tools => l10n.sectionToolsIntro,
  };

  String _emptyMessage(AppLocalizations l10n) =>
      section == AppSection.tools
          ? l10n.sectionToolsPreparing
          : l10n.sectionMaterialsPreparing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final resources = _resources;

    return Scaffold(
      appBar: AppBar(title: Text(_title(l10n))),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
          children: [
            Text(
              _description(l10n),
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 17,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 22),
            if (_error != null)
              SectionEmptyState(
                icon: Icons.error_outline,
                message: l10n.materialLocaleUnavailable,
              )
            else if (resources.isEmpty &&
                LearningCatalog.visibleBySection(section).isNotEmpty)
              const Center(child: CircularProgressIndicator())
            else if (resources.isEmpty)
              SectionEmptyState(
                icon: section.icon,
                message: _emptyMessage(l10n),
              )
            else
              ...resources.map(
                (resource) => LearningResourceCard(
                  resource: resource,
                  title: resource.title,
                  subtitle: resource.subtitle,
                  onTap: () => widget.resourceNavigator.open(resource),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
