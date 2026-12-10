import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/core/catalog/learning_catalog.dart';
import 'package:taqwa_academy/core/navigation/resource_navigator.dart';
import 'package:taqwa_academy/features/learning/data/learning_content_service.dart';
import 'package:taqwa_academy/features/learning/presentation/screens/learning_resource_contents_screen.dart';
import 'package:taqwa_academy/features/learning/presentation/screens/learning_screen.dart';
import 'package:taqwa_academy/shared/data/learning_progress_repository.dart';
import 'package:taqwa_academy/shared/data/notes_repository.dart';

void main() {
  const resourceId = LearningCatalog.prayerCourseResourceId;

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('preparing course UI in Learning and contents screen', (
    tester,
  ) async {
    final service = LearningContentService(locale: const Locale('ru'));
    final navigator = ResourceNavigator(
      learningNavigatorKey: GlobalKey<NavigatorState>(),
      onSwitchToLearningTab: () {},
    );

    await tester.pumpWidget(
      _localizedApp(
        LearningResourceContentsScreen(
          resourceId: resourceId,
          contentService: service,
          progressRepository: LearningProgressRepository(),
          notesRepository: NotesRepository(),
        ),
        locale: const Locale('ru'),
      ),
    );
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();

    expect(find.byKey(const Key('course-preparing-view')), findsOneWidget);
    expect(find.text('Начать курс'), findsNothing);
    expect(find.text('Продолжить курс'), findsNothing);
    expect(find.text('0%'), findsNothing);
    expect(find.text('Урок 1'), findsNothing);
    expect(find.text('Вернуться в «Обучение»'), findsOneWidget);

    await tester.pumpWidget(
      _localizedApp(
        LearningScreen(resourceNavigator: navigator, contentService: service),
        locale: const Locale('ru'),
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
    expect(find.text('Материалы курса готовятся'), findsOneWidget);
    expect(find.text('В подготовке'), findsOneWidget);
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
