import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/catalog/learning_catalog.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/navigation/resource_navigator.dart';
import 'package:taqwa_academy/core/theme/app_palette.dart';
import 'package:taqwa_academy/features/development/presentation/development_strings.dart';
import 'package:taqwa_academy/features/home/data/home_continue_service.dart';
import 'package:taqwa_academy/features/home/domain/home_content.dart';
import 'package:taqwa_academy/features/home/presentation/widgets/home_compact_prayer_card.dart';
import 'package:taqwa_academy/features/home/presentation/widgets/home_continue_hero_card.dart';
import 'package:taqwa_academy/features/home/presentation/widgets/home_daily_wisdom_card.dart';
import 'package:taqwa_academy/features/home/presentation/widgets/home_greeting.dart';
import 'package:taqwa_academy/features/home/presentation/widgets/home_greeting_header.dart';
import 'package:taqwa_academy/features/home/presentation/widgets/home_quick_actions_row.dart';
import 'package:taqwa_academy/features/ridha_path/presentation/ridha_path_strings.dart';
import 'package:taqwa_academy/features/ridha_path/presentation/widgets/home_ridha_path_entry.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.deps,
    required this.resourceNavigator,
    required this.refreshListenable,
    required this.onGoalChanged,
    this.onOpenLearningTab,
  });

  final AppDependencies deps;
  final ResourceNavigator resourceNavigator;
  final ValueListenable<int> refreshListenable;
  final VoidCallback onGoalChanged;
  final VoidCallback? onOpenLearningTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  HomeContent? _homeContent;
  HomeContinueMaterial? _continueMaterial;
  bool _loading = true;
  Object? _error;

  late final HomeContinueService _continueService = HomeContinueService(
    contentService: widget.deps.learningContentService,
    progressRepository: widget.deps.progressRepository,
    topicStudyRepository: widget.deps.topicStudyRepository,
  );

  Locale? _loadedLocale;

  @override
  void initState() {
    super.initState();
    widget.refreshListenable.addListener(_load);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (_loadedLocale != locale) {
      _loadedLocale = locale;
      widget.deps.homeContentService.updateLocale(locale);
      _load();
    }
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshListenable != widget.refreshListenable) {
      oldWidget.refreshListenable.removeListener(_load);
      widget.refreshListenable.addListener(_load);
    }
  }

  @override
  void dispose() {
    widget.refreshListenable.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final strings = DevelopmentStrings(
        AppLocalizations.of(context)!,
        topicsCatalog: widget.deps.topicsCatalogService,
      );
      final homeContent = await widget.deps.homeContentService.load();
      final continueMaterial = await _continueService.getLastOpened(
        topicTitle: strings.topicTitle,
        topicDescription: strings.topicDescription,
      );

      if (!mounted) return;
      setState(() {
        _homeContent = homeContent;
        _continueMaterial = continueMaterial;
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

  void _openContinue(HomeContinueMaterial material) {
    switch (material.kind) {
      case HomeContinueKind.topic:
        Navigator.of(
          context,
        ).pushNamed(AppRoutes.patiencePath, arguments: material.id);
      case HomeContinueKind.book:
      case HomeContinueKind.course:
        if (material.lastPositionId != null) {
          widget.resourceNavigator.openPosition(
            resourceId: material.id,
            positionId: material.lastPositionId!,
          );
          return;
        }
        final resource = LearningCatalog.findById(material.id);
        if (resource != null) {
          widget.resourceNavigator.open(resource);
        }
    }
  }

  IconData _continueIcon(HomeContinueMaterial material) => switch (material
      .kind) {
    HomeContinueKind.topic => Icons.menu_book_outlined,
    HomeContinueKind.book => Icons.auto_stories_outlined,
    HomeContinueKind.course => Icons.school_outlined,
  };

  void _openDuaSection() {
    Navigator.of(context).pushNamed(AppRoutes.duasHub);
  }

  void _openJournal() {
    Navigator.of(context).pushNamed(AppRoutes.heartJournal);
  }

  void _openRidhaPath() {
    Navigator.of(context).pushNamed(AppRoutes.ridhaPath);
  }

  void _openCourses() {
    widget.onOpenLearningTab?.call();
  }

  void _startLearning() {
    if (widget.onOpenLearningTab != null) {
      widget.onOpenLearningTab!();
      return;
    }
    Navigator.of(context).pushNamed(AppRoutes.goalSelection);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final ridhaStrings = RidhaPathStrings(l10n);
    final greeting = homeGreetingForTime(l10n, DateTime.now());
    final dailyQuote =
        _homeContent?.prayerCard.quoteForDay(DateTime.now()) ??
        const HomeDailyQuote(text: '', source: '');

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          color: palette.primary,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              HomeGreetingHeader(
                greeting: greeting,
                subtitle: l10n.welcomeSubtitle,
              ),
              const SizedBox(height: 20),
              if (_loading && _homeContent == null)
                SizedBox(
                  height: 240,
                  child: Center(
                    child: CircularProgressIndicator(color: palette.primary),
                  ),
                )
              else if (_error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    l10n.contentLoadError,
                    style: TextStyle(color: palette.textMuted),
                  ),
                )
              else if (_homeContent != null) ...[
                HomeCompactPrayerCard(
                  service: widget.deps.prayerTimesService,
                  l10n: l10n,
                  onSetupLocation:
                      () => Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.prayerLocation).then((_) {
                        if (mounted) setState(() {});
                      }),
                ),
                const SizedBox(height: 24),
                HomeRidhaPathEntry(
                  title: ridhaStrings.homeTitle,
                  subtitle: ridhaStrings.homeSlogan,
                  openLabel: ridhaStrings.openRoute,
                  onOpen: _openRidhaPath,
                ),
                const SizedBox(height: 24),
                HomeContinueHeroCard(
                  sectionTitle: l10n.homeContinueLearning,
                  title: _continueMaterial?.title ?? l10n.homeNoContinueTitle,
                  subtitle:
                      _continueMaterial?.lastPositionTitle ??
                      _continueMaterial?.subtitle ??
                      l10n.homeNoContinueSubtitle,
                  continueLabel: l10n.homeContinueButton,
                  progress: _continueMaterial?.progress,
                  icon:
                      _continueMaterial != null
                          ? _continueIcon(_continueMaterial!)
                          : Icons.explore_outlined,
                  isEmpty: _continueMaterial == null,
                  emptyTitle: l10n.homeNoContinueTitle,
                  emptySubtitle: l10n.homeNoContinueSubtitle,
                  onContinue:
                      () =>
                          _continueMaterial != null
                              ? _openContinue(_continueMaterial!)
                              : _startLearning(),
                  onStartLearning: _startLearning,
                ),
                const SizedBox(height: 24),
                HomeDailyWisdomCard(
                  sectionTitle: l10n.homeDailyWisdom,
                  quote: dailyQuote,
                  applyLabel: l10n.homeApplyInLife,
                  appliedMessage: l10n.homeWisdomApplied,
                ),
                const SizedBox(height: 24),
                HomeQuickActionsRow(
                  sectionTitle: l10n.homeQuickActions,
                  duaLabel: l10n.homeQuickDua,
                  journalLabel: l10n.homeQuickJournal,
                  coursesLabel: l10n.homeQuickCourses,
                  onDua: _openDuaSection,
                  onJournal: _openJournal,
                  onCourses: _openCourses,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
