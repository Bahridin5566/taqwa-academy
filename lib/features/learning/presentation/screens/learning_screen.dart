import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:taqwa_academy/core/catalog/learning_catalog.dart';
import 'package:taqwa_academy/core/catalog/learning_resource.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/core/navigation/resource_navigator.dart';
import 'package:taqwa_academy/features/learning/data/learning_content_service.dart';

/// Base learning tab screen — lists available catalog materials.
class LearningScreen extends StatefulWidget {
  const LearningScreen({
    super.key,
    required this.resourceNavigator,
    required this.contentService,
  });

  final ResourceNavigator resourceNavigator;
  final LearningContentService contentService;

  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

enum _LearningFilter { all, books, courses }

class _LearningScreenState extends State<LearningScreen> {
  _LearningFilter _filter = _LearningFilter.all;
  List<LearningResource> _resources = [];
  Object? _error;
  Locale? _loadedLocale;
  int _loadGeneration = 0;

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
    for (final catalogResource in LearningCatalog.availableResources) {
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

  List<LearningResource> get _filteredResources =>
      _resources.where((resource) {
        return switch (_filter) {
          _LearningFilter.all => true,
          _LearningFilter.books => resource.type == LearningResourceType.book,
          _LearningFilter.courses =>
            resource.type == LearningResourceType.course,
        };
      }).toList();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final resources = _filteredResources;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              l10n.learningTitle,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  key: const Key('learning-filter-all'),
                  label: Text(l10n.learningAll),
                  selected: _filter == _LearningFilter.all,
                  onSelected:
                      (_) => setState(() => _filter = _LearningFilter.all),
                ),
                ChoiceChip(
                  key: const Key('learning-filter-books'),
                  label: Text(l10n.learningBooks),
                  selected: _filter == _LearningFilter.books,
                  onSelected:
                      (_) => setState(() => _filter = _LearningFilter.books),
                ),
                ChoiceChip(
                  key: const Key('learning-filter-courses'),
                  label: Text(l10n.learningCourses),
                  selected: _filter == _LearningFilter.courses,
                  onSelected:
                      (_) => setState(() => _filter = _LearningFilter.courses),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_error != null)
              ListTile(
                leading: const Icon(Icons.error_outline),
                title: Text(l10n.contentLoadError),
                subtitle: Text(l10n.materialLocaleUnavailable),
                trailing: IconButton(
                  tooltip: l10n.retry,
                  onPressed: _load,
                  icon: const Icon(Icons.refresh),
                ),
              )
            else if (_resources.isEmpty)
              const Center(child: CircularProgressIndicator())
            else if (resources.isEmpty)
              Text(l10n.comingSoon)
            else
              ...resources.map(
                (resource) => Card(
                  key: Key('learning-resource-${resource.id}'),
                  child: ListTile(
                    leading: Icon(
                      resource.type == LearningResourceType.course
                          ? Icons.school_outlined
                          : Icons.menu_book_outlined,
                    ),
                    title: Text(resource.title),
                    subtitle:
                        resource.subtitle.isEmpty && !resource.isPreparing
                            ? null
                            : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (resource.subtitle.isNotEmpty)
                                  Text(resource.subtitle),
                                if (resource.isPreparing) ...[
                                  if (resource.subtitle.isNotEmpty)
                                    const SizedBox(height: 4),
                                  Text(
                                    l10n.courseStatusPreparing,
                                    style: const TextStyle(
                                      color: AppColors.accent,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => widget.resourceNavigator.open(resource),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
