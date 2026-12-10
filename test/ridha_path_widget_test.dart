import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/core/l10n/fallback_localizations.dart';
import 'package:taqwa_academy/core/l10n/locale_service.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/theme/app_theme.dart';
import 'package:taqwa_academy/features/development/data/topics_catalog_service.dart';
import 'package:taqwa_academy/features/duas/domain/dua_detail_route_args.dart';
import 'package:taqwa_academy/features/ridha_path/data/ridha_path_catalog.dart';
import 'package:taqwa_academy/features/ridha_path/data/ridha_path_stage_content.dart';
import 'package:taqwa_academy/features/ridha_path/presentation/screens/ridha_path_screen.dart';
import 'package:taqwa_academy/features/ridha_path/presentation/screens/ridha_path_stage_screen.dart';
import 'package:taqwa_academy/features/ridha_path/presentation/widgets/home_ridha_path_entry.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final catalogs = <String, TopicsCatalogService>{};

  setUpAll(() async {
    for (final languageCode in const ['ru', 'tg', 'uz', 'en']) {
      final catalog = TopicsCatalogService(locale: Locale(languageCode));
      await catalog.ensureLoaded();
      catalogs[languageCode] = catalog;
    }
  });

  Widget wrap({
    required Widget home,
    Locale locale = const Locale('ru'),
    RouteFactory? onGenerateRoute,
  }) {
    return MaterialApp(
      locale: locale,
      theme: AppTheme.light(),
      supportedLocales: LocaleService.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        FallbackMaterialLocalizationsDelegate(),
        FallbackWidgetsLocalizationsDelegate(),
        FallbackCupertinoLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      onGenerateRoute: onGenerateRoute,
      home: home,
    );
  }

  testWidgets('home entry invokes its navigation callback', (tester) async {
    var opened = false;
    await tester.pumpWidget(
      wrap(
        home: HomeRidhaPathEntry(
          title: 'Foundation of the Day',
          subtitle: 'Five stages',
          openLabel: 'Open',
          onOpen: () => opened = true,
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    expect(opened, isTrue);
  });

  testWidgets('hub renders all five stages without overflow at 360 px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(home: const RidhaPathScreen()));
    await tester.pump();

    expect(find.byType(RidhaPathScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final languageCode in const ['ru', 'tg', 'uz', 'en']) {
    testWidgets('stage screen builds in $languageCode', (tester) async {
      await tester.pumpWidget(
        wrap(
          locale: Locale(languageCode),
          home: RidhaPathStageScreen(
            stageId: RidhaPathCatalog.beginWithAllah,
            topicsCatalog: catalogs[languageCode]!,
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(RidhaPathStageScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('published knowledge item navigates with correct topic id', (
    tester,
  ) async {
    Object? routedArgument;
    final content =
        RidhaPathStageContentCatalog.forStage(
          stageId: RidhaPathCatalog.beginWithAllah,
          languageCode: 'ru',
        )!;
    final publishedLabel = content.strengthenKnowledge.first;

    await tester.pumpWidget(
      wrap(
        home: RidhaPathStageScreen(
          stageId: RidhaPathCatalog.beginWithAllah,
          topicsCatalog: catalogs['ru']!,
        ),
        onGenerateRoute: (settings) {
          if (settings.name == AppRoutes.patiencePath) {
            routedArgument = settings.arguments;
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => const Scaffold(body: Text('topic-route')),
            );
          }
          return null;
        },
      ),
    );

    await tester.scrollUntilVisible(
      find.text(publishedLabel),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(publishedLabel));
    await tester.pumpAndSettle();

    expect(routedArgument, 'topic_worship_sincerity');
    expect(find.text('topic-route'), findsOneWidget);
  });

  testWidgets('dua knowledge item opens the curated dua collection', (
    tester,
  ) async {
    Object? routedArgument;
    final content =
        RidhaPathStageContentCatalog.forStage(
          stageId: RidhaPathCatalog.beginWithAllah,
          languageCode: 'ru',
        )!;
    final duaLabel = content.strengthenKnowledge[4];

    await tester.pumpWidget(
      wrap(
        home: RidhaPathStageScreen(
          stageId: RidhaPathCatalog.beginWithAllah,
          topicsCatalog: catalogs['ru']!,
        ),
        onGenerateRoute: (settings) {
          if (settings.name == AppRoutes.duaDetail) {
            routedArgument = settings.arguments;
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => const Scaffold(body: Text('dua-route')),
            );
          }
          return null;
        },
      ),
    );

    await tester.scrollUntilVisible(
      find.text(duaLabel),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(duaLabel));
    await tester.pumpAndSettle();

    final args = routedArgument! as DuaDetailRouteArgs;
    expect(args.itemId, 'begin_with_allah_duas');
    expect(args.catalogTitle, duaLabel);
    expect(find.text('dua-route'), findsOneWidget);
  });

  testWidgets('preparing knowledge item is disabled and does not navigate', (
    tester,
  ) async {
    var navigationCount = 0;
    final content =
        RidhaPathStageContentCatalog.forStage(
          stageId: RidhaPathCatalog.beginWithAllah,
          languageCode: 'ru',
        )!;
    final preparingLabel = content.strengthenKnowledge[1];

    await tester.pumpWidget(
      wrap(
        home: RidhaPathStageScreen(
          stageId: RidhaPathCatalog.beginWithAllah,
          topicsCatalog: catalogs['ru']!,
        ),
        onGenerateRoute: (settings) {
          navigationCount++;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => const Scaffold(body: Text('unexpected-route')),
          );
        },
      ),
    );

    await tester.scrollUntilVisible(
      find.text(preparingLabel),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(preparingLabel));
    await tester.pump();

    expect(navigationCount, 0);
    expect(find.text('Материал готовится'), findsWidgets);
    expect(find.text('unexpected-route'), findsNothing);
  });

  testWidgets('unknown stage renders fallback without crashing', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        home: RidhaPathStageScreen(
          stageId: 'unknown-stage',
          topicsCatalog: catalogs['ru']!,
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(RidhaPathStageScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
