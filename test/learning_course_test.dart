import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/core/catalog/app_section.dart';
import 'package:taqwa_academy/core/catalog/learning_catalog.dart';
import 'package:taqwa_academy/core/catalog/learning_resource.dart';
import 'package:taqwa_academy/core/navigation/resource_navigator.dart';
import 'package:taqwa_academy/features/home/presentation/screens/section_hub_screen.dart';
import 'package:taqwa_academy/features/learning/data/learning_content_service.dart';
import 'package:taqwa_academy/features/learning/presentation/screens/learning_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const resourceId = LearningCatalog.prayerCourseResourceId;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('manifest loads as preparing course in all four locales', () async {
    for (final code in ['tg', 'ru', 'en', 'uz']) {
      final service = LearningContentService(locale: Locale(code));
      final resource = await service.getResource(resourceId);
      final lessons = await service.getLessons(resource.id);

      expect(resource.id, resourceId);
      expect(resource.language, code);
      expect(resource.type, LearningResourceType.course);
      expect(resource.isPreparing, isTrue);
      expect(resource.publicationStatus, 'preparing');
      expect(resource.groups.length, 5);
      expect(resource.groups.every((group) => group.lessonIds.isEmpty), isTrue);
      expect(lessons, isEmpty);
    }
  });

  test('course uses strict locale without falling back to Tajik', () async {
    final service = LearningContentService(locale: const Locale('fr'));

    await expectLater(
      service.getResource(resourceId),
      throwsA(
        isA<LearningContentException>().having(
          (error) => error.error,
          'error',
          LearningContentError.unavailable,
        ),
      ),
    );
  });

  test('catalog exposes course in worship and course filters', () {
    final worship = LearningCatalog.visibleBySection(AppSection.worship);
    final courses = LearningCatalog.availableResources.where(
      (resource) => resource.type == LearningResourceType.course,
    );

    expect(worship.map((resource) => resource.id), contains(resourceId));
    expect(courses.map((resource) => resource.id), contains(resourceId));
  });

  testWidgets('ResourceNavigator opens the universal resource route', (
    tester,
  ) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    var switched = false;
    Object? routeArguments;
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        onGenerateRoute: (settings) {
          routeArguments = settings.arguments;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => Text(settings.name ?? 'root'),
          );
        },
      ),
    );
    final navigator = ResourceNavigator(
      learningNavigatorKey: navigatorKey,
      onSwitchToLearningTab: () => switched = true,
    );

    navigator.open(LearningCatalog.findById(resourceId)!);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(switched, isTrue);
    expect(routeArguments, resourceId);
    expect(navigatorKey.currentState?.canPop(), isTrue);
  });

  testWidgets('course appears in Learning Courses filter', (tester) async {
    final service = LearningContentService(locale: const Locale('en'));
    final navigator = ResourceNavigator(
      learningNavigatorKey: GlobalKey<NavigatorState>(),
      onSwitchToLearningTab: () {},
    );
    await tester.pumpWidget(
      _localizedApp(
        LearningScreen(resourceNavigator: navigator, contentService: service),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('learning-filter-courses')));
    await tester.pump();

    expect(
      find.byKey(const Key('learning-resource-prayer_step_by_step')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('learning-resource-encyclopedia_character')),
      findsNothing,
    );
  });

  testWidgets('course appears in Worship section with preparing subtitle', (
    tester,
  ) async {
    final service = LearningContentService(locale: const Locale('ru'));
    final navigator = ResourceNavigator(
      learningNavigatorKey: GlobalKey<NavigatorState>(),
      onSwitchToLearningTab: () {},
    );
    await tester.pumpWidget(
      _localizedApp(
        SectionHubScreen(
          section: AppSection.worship,
          resourceNavigator: navigator,
          contentService: service,
        ),
        locale: const Locale('ru'),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();

    expect(find.text('Намаз шаг за шагом'), findsOneWidget);
    expect(find.text('Материалы курса готовятся'), findsOneWidget);
  });
}

Widget _localizedApp(Widget home, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: home,
  );
}
