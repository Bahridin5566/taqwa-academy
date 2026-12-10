import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/catalog/app_section.dart';
import 'package:taqwa_academy/core/l10n/locale_service.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/navigation/resource_navigator.dart';
import 'package:taqwa_academy/core/navigation/tab_navigation_controller.dart';
import 'package:taqwa_academy/core/navigation/tab_navigator.dart';
import 'package:taqwa_academy/features/development/data/development_catalog.dart';
import 'package:taqwa_academy/features/development/domain/development_area.dart';
import 'package:taqwa_academy/features/development/presentation/screens/active_path_screen.dart';
import 'package:taqwa_academy/features/development/presentation/screens/character_subgoals_screen.dart';
import 'package:taqwa_academy/features/development/presentation/screens/daily_practice_screen.dart';
import 'package:taqwa_academy/features/development/presentation/screens/development_area_screen.dart';
import 'package:taqwa_academy/features/development/presentation/screens/development_screen.dart';
import 'package:taqwa_academy/features/development/presentation/screens/goal_selection_screen.dart';
import 'package:taqwa_academy/features/development/presentation/screens/path_completion_screen.dart';
import 'package:taqwa_academy/features/development/presentation/screens/topic_detail_screen.dart';
import 'package:taqwa_academy/features/development/presentation/screens/practice_selection_screen.dart';
import 'package:taqwa_academy/features/development/presentation/screens/self_reflection_screen.dart';
import 'package:taqwa_academy/features/duas/domain/dua_detail_route_args.dart';
import 'package:taqwa_academy/features/duas/presentation/screens/duas_screens.dart';
import 'package:taqwa_academy/features/home/presentation/screens/home_screen.dart';
import 'package:taqwa_academy/features/home/presentation/screens/section_hub_screen.dart';
import 'package:taqwa_academy/features/learning/presentation/screens/learning_content_screen.dart';
import 'package:taqwa_academy/features/learning/presentation/screens/learning_resource_contents_screen.dart';
import 'package:taqwa_academy/features/learning/presentation/screens/learning_screen.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/screens/prayer_location_screen.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/screens/prayer_times_screen.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/screens/prayer_times_settings_screen.dart';
import 'package:taqwa_academy/features/journal/presentation/screens/heart_journal_entry_screen.dart';
import 'package:taqwa_academy/features/journal/presentation/screens/heart_journal_screen.dart';
import 'package:taqwa_academy/features/my/presentation/screens/my_screen.dart';
import 'package:taqwa_academy/features/ridha_path/presentation/screens/ridha_path_screen.dart';
import 'package:taqwa_academy/features/ridha_path/presentation/screens/ridha_path_stage_screen.dart';
import 'package:taqwa_academy/features/settings/presentation/screens/settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.deps,
    required this.onLocaleChanged,
  });

  final AppDependencies deps;
  final LocaleChangeCallback onLocaleChanged;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  static const int _homeIndex = 0;

  int _currentIndex = _homeIndex;
  final _homeRefresh = ValueNotifier<int>(0);
  final _developmentRefresh = ValueNotifier<int>(0);

  /// Created once; never recreated in [build] (Stage 8A.1).
  final List<GlobalKey<NavigatorState>> _navigatorKeys = List.generate(
    5,
    (_) => GlobalKey<NavigatorState>(),
  );

  late final TabNavigationController _tabs = TabNavigationController(
    navigatorKeys: _navigatorKeys,
    homeIndex: _homeIndex,
    currentIndex: () => _currentIndex,
    setCurrentIndex: (index) => setState(() => _currentIndex = index),
  );

  late final ResourceNavigator _resourceNavigator = ResourceNavigator(
    learningNavigatorKey: _navigatorKeys[2],
    onSwitchToLearningTab: () => _tabs.onTabSelected(2),
  );

  void _onStudiedChanged() {
    _homeRefresh.value++;
    _developmentRefresh.value++;
    setState(() {});
  }

  void _onGoalChanged() => _onStudiedChanged();

  void _onTabTapped(int index) {
    _tabs.onTabSelected(
      index,
      onSelected: () {
        if (index == 0) {
          _homeRefresh.value++;
        }
        if (index == 1) {
          _developmentRefresh.value++;
        }
      },
    );
  }

  Future<void> _onShellPopInvoked(bool didPop, Object? result) async {
    if (didPop) return;
    final shouldExit = await _tabs.handleSystemBack();
    await _tabs.exitAppIfNeeded(shouldExit);
  }

  Widget _goalSelectionScreen() =>
      GoalSelectionScreen(deps: widget.deps, onGoalSelected: _onGoalChanged);

  Widget _activePathScreen(String goalId) => ActivePathScreen(
    deps: widget.deps,
    goalId: goalId,
    resourceNavigator: _resourceNavigator,
    onGoalChanged: _onGoalChanged,
  );

  Widget _topicDetailScreen(String topicId) => TopicDetailScreen(
    deps: widget.deps,
    topicId: topicId,
    onStudiedChanged: _onStudiedChanged,
  );

  Route<dynamic>? _sharedDevelopmentRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.characterSubgoals:
        return MaterialPageRoute<void>(
          settings: settings,
          builder:
              (_) => CharacterSubgoalsScreen(
                deps: widget.deps,
                onGoalChanged: _onGoalChanged,
              ),
        );
      case AppRoutes.patiencePath:
        final topicId =
            settings.arguments as String? ??
            DevelopmentCatalog.goalDevelopPatience;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => _topicDetailScreen(topicId),
        );
      case AppRoutes.practiceSelection:
        return MaterialPageRoute<void>(
          settings: settings,
          builder:
              (_) => PracticeSelectionScreen(
                deps: widget.deps,
                onGoalChanged: _onGoalChanged,
              ),
        );
      case AppRoutes.dailyPractice:
        return MaterialPageRoute<void>(
          settings: settings,
          builder:
              (_) => DailyPracticeScreen(
                deps: widget.deps,
                onGoalChanged: _onGoalChanged,
              ),
        );
      case AppRoutes.selfReflection:
        final args = settings.arguments! as Map<String, dynamic>;
        return MaterialPageRoute<void>(
          settings: settings,
          builder:
              (_) => SelfReflectionScreen(
                deps: widget.deps,
                goalId: args['goalId'] as String,
                promptIds: (args['promptIds'] as List<dynamic>).cast<String>(),
                onGoalChanged: _onGoalChanged,
                advanceOnComplete: args['advanceOnComplete'] as bool? ?? false,
                completePath: args['completePath'] as bool? ?? false,
              ),
        );
      case AppRoutes.pathCompletion:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute<void>(
          settings: settings,
          builder:
              (_) => PathCompletionScreen(
                deps: widget.deps,
                resourceNavigator: _resourceNavigator,
                onGoalChanged: _onGoalChanged,
                completedPathIndex: args?['completedPathIndex'] as int?,
              ),
        );
      case AppRoutes.heartJournalEntry:
        final args = settings.arguments! as HeartJournalEntryArgs;
        return MaterialPageRoute<void>(
          settings: settings,
          builder:
              (_) => HeartJournalEntryScreen(deps: widget.deps, args: args),
        );
      case AppRoutes.ridhaPath:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const RidhaPathScreen(),
        );
      case AppRoutes.ridhaPathStage:
        final stageId = settings.arguments! as String;
        return MaterialPageRoute<void>(
          settings: settings,
          builder:
              (_) => RidhaPathStageScreen(
                stageId: stageId,
                topicsCatalog: widget.deps.topicsCatalogService,
              ),
        );
      default:
        return null;
    }
  }

  Route<dynamic> _homeRoutes(RouteSettings settings) {
    final shared = _sharedDevelopmentRoute(settings);
    if (shared != null) return shared;

    switch (settings.name) {
      case AppRoutes.duasHub:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => DuasHubScreen(deps: widget.deps),
        );
      case AppRoutes.duaDetail:
        final args = DuaDetailRouteArgs.parse(settings.arguments);
        final itemId = args?.itemId ?? settings.arguments! as String;
        return MaterialPageRoute<void>(
          settings: settings,
          builder:
              (_) => DuaDetailScreen(
                deps: widget.deps,
                itemId: itemId,
                catalogTitle: args?.catalogTitle,
                sectionId: args?.sectionId,
              ),
        );
      case AppRoutes.duasSection:
        final sectionId = settings.arguments! as String;
        return MaterialPageRoute<void>(
          settings: settings,
          builder:
              (_) => DuasSectionScreen(deps: widget.deps, sectionId: sectionId),
        );
      case AppRoutes.duasFavorites:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => DuasFavoritesScreen(deps: widget.deps),
        );
      case AppRoutes.sectionHub:
        final section = settings.arguments! as AppSection;
        return MaterialPageRoute<void>(
          settings: settings,
          builder:
              (_) => SectionHubScreen(
                section: section,
                resourceNavigator: _resourceNavigator,
                contentService: widget.deps.learningContentService,
              ),
        );
      case AppRoutes.goalSelection:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => _goalSelectionScreen(),
        );
      case AppRoutes.activePath:
        final goalId = settings.arguments! as String;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => _activePathScreen(goalId),
        );
      case AppRoutes.patiencePath:
        final topicId =
            settings.arguments as String? ??
            DevelopmentCatalog.goalDevelopPatience;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => _topicDetailScreen(topicId),
        );
      case AppRoutes.prayerTimes:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => PrayerTimesScreen(deps: widget.deps),
        );
      case AppRoutes.prayerLocation:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => PrayerLocationScreen(deps: widget.deps),
        );
      case AppRoutes.prayerTimesSettings:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => PrayerTimesSettingsScreen(deps: widget.deps),
        );
      case AppRoutes.myReflections:
      case AppRoutes.heartJournal:
        return MaterialPageRoute<void>(
          settings: settings,
          builder:
              (_) => HeartJournalScreen(
                deps: widget.deps,
                resourceNavigator: _resourceNavigator,
              ),
        );
      case AppRoutes.developmentArea:
        final areaId = settings.arguments! as DevelopmentAreaId;
        return MaterialPageRoute<void>(
          settings: settings,
          builder:
              (_) => DevelopmentAreaScreen(areaId: areaId, deps: widget.deps),
        );
      case AppRoutes.home:
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder:
              (_) => HomeScreen(
                deps: widget.deps,
                resourceNavigator: _resourceNavigator,
                refreshListenable: _homeRefresh,
                onGoalChanged: _onGoalChanged,
                onOpenLearningTab: () => _tabs.onTabSelected(2),
              ),
        );
    }
  }

  Route<dynamic> _developmentRoutes(RouteSettings settings) {
    final shared = _sharedDevelopmentRoute(settings);
    if (shared != null) return shared;

    switch (settings.name) {
      case AppRoutes.goalSelection:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => _goalSelectionScreen(),
        );
      case AppRoutes.activePath:
        final goalId = settings.arguments! as String;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => _activePathScreen(goalId),
        );
      case AppRoutes.patiencePath:
        final topicId =
            settings.arguments as String? ??
            DevelopmentCatalog.goalDevelopPatience;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => _topicDetailScreen(topicId),
        );
      case AppRoutes.developmentArea:
        final areaId = settings.arguments! as DevelopmentAreaId;
        return MaterialPageRoute<void>(
          settings: settings,
          builder:
              (_) => DevelopmentAreaScreen(areaId: areaId, deps: widget.deps),
        );
      case AppRoutes.development:
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder:
              (_) => DevelopmentScreen(
                deps: widget.deps,
                onStudiedChanged: _onStudiedChanged,
              ),
        );
    }
  }

  Route<dynamic> _learningRoutes(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.resourceContents:
        final resourceId = settings.arguments! as String;
        return MaterialPageRoute<void>(
          settings: settings,
          builder:
              (_) => LearningResourceContentsScreen(
                resourceId: resourceId,
                contentService: widget.deps.learningContentService,
                progressRepository: widget.deps.progressRepository,
                notesRepository: widget.deps.notesRepository,
              ),
        );
      case AppRoutes.learningContent:
        final args = settings.arguments! as LearningPositionRouteArgs;
        return MaterialPageRoute<void>(
          settings: settings,
          builder:
              (_) => LearningContentScreen(
                resourceId: args.resourceId,
                lessonId: args.positionId,
                contentService: widget.deps.learningContentService,
                progressRepository: widget.deps.progressRepository,
                notesRepository: widget.deps.notesRepository,
              ),
        );
      case AppRoutes.learning:
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder:
              (_) => LearningScreen(
                resourceNavigator: _resourceNavigator,
                contentService: widget.deps.learningContentService,
              ),
        );
    }
  }

  Route<dynamic> _myRoutes(RouteSettings settings) {
    final shared = _sharedDevelopmentRoute(settings);
    if (shared != null) return shared;

    switch (settings.name) {
      case AppRoutes.myReflections:
      case AppRoutes.heartJournal:
        return MaterialPageRoute<void>(
          settings: settings,
          builder:
              (_) => HeartJournalScreen(
                deps: widget.deps,
                resourceNavigator: _resourceNavigator,
              ),
        );
      case AppRoutes.goalSelection:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => _goalSelectionScreen(),
        );
      case AppRoutes.activePath:
        final goalId = settings.arguments! as String;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => _activePathScreen(goalId),
        );
      case AppRoutes.patiencePath:
        final topicId =
            settings.arguments as String? ??
            DevelopmentCatalog.goalDevelopPatience;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => _topicDetailScreen(topicId),
        );
      case AppRoutes.my:
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => MyScreen(deps: widget.deps),
        );
    }
  }

  Route<dynamic> _settingsRoutes(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder:
          (_) => SettingsScreen(
            deps: widget.deps,
            onLocaleChanged: widget.onLocaleChanged,
          ),
    );
  }

  Widget _tabNavigator({
    required int index,
    required Route<dynamic> Function(RouteSettings) onGenerateRoute,
  }) {
    final navigatorKey = _navigatorKeys[index];
    return NavigatorPopHandler<void>(
      enabled: _currentIndex == index,
      // CRITICAL (8A.1): use canPop-guarded pop — never remove the root route.
      // Unsafe `.pop()` here emptied nested history after idle/stale PopScope.
      onPopWithResult: (_) => _tabs.popActiveTabSafely(),
      child: TabNavigator(
        navigatorKey: navigatorKey,
        onGenerateRoute: onGenerateRoute,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _homeRefresh.dispose();
    _developmentRefresh.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _tabs.updateLifecycle(state);
    // Resume may refresh prayer data only — never mutate navigation stacks.
    if (state == AppLifecycleState.resumed) {
      widget.deps.prayerTimesService.onAppResume();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: _onShellPopInvoked,
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: [
            _tabNavigator(index: 0, onGenerateRoute: _homeRoutes),
            _tabNavigator(index: 1, onGenerateRoute: _developmentRoutes),
            _tabNavigator(index: 2, onGenerateRoute: _learningRoutes),
            _tabNavigator(index: 3, onGenerateRoute: _myRoutes),
            _tabNavigator(index: 4, onGenerateRoute: _settingsRoutes),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _onTabTapped,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: l10n.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.menu_book_outlined),
              selectedIcon: const Icon(Icons.menu_book),
              label: l10n.navTopics,
            ),
            NavigationDestination(
              icon: const Icon(Icons.school_outlined),
              selectedIcon: const Icon(Icons.school),
              label: l10n.navLearning,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person),
              label: l10n.navMy,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings),
              label: l10n.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}
