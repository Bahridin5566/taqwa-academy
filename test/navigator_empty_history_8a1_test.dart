import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/core/navigation/tab_navigation_controller.dart';

class _TabHarness extends StatefulWidget {
  const _TabHarness({required this.onReady});

  final void Function(
    TabNavigationController tabs,
    List<GlobalKey<NavigatorState>> keys,
  )
  onReady;

  @override
  State<_TabHarness> createState() => _TabHarnessState();
}

class _TabHarnessState extends State<_TabHarness> {
  final keys = List.generate(3, (_) => GlobalKey<NavigatorState>());
  late final TabNavigationController tabs;
  var index = 0;

  @override
  void initState() {
    super.initState();
    tabs = TabNavigationController(
      navigatorKeys: keys,
      homeIndex: 0,
      currentIndex: () => index,
      setCurrentIndex: (i) => setState(() => index = i),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onReady(tabs, keys);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: IndexedStack(
          index: index,
          children: [
            for (var i = 0; i < 3; i++)
              Navigator(
                key: keys[i],
                onGenerateRoute: (settings) {
                  if (settings.name == '/child') {
                    return MaterialPageRoute<void>(
                      settings: settings,
                      builder: (_) => const Scaffold(body: Text('child')),
                    );
                  }
                  return MaterialPageRoute<void>(
                    settings: settings,
                    builder: (_) => Scaffold(body: Text('root-$i')),
                  );
                },
              ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: tabs.onTabSelected,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.book), label: 'Topics'),
            NavigationDestination(icon: Icon(Icons.school), label: 'Learn'),
          ],
        ),
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<({TabNavigationController tabs, List<GlobalKey<NavigatorState>> keys})>
  pumpHarness(WidgetTester tester) async {
    late TabNavigationController tabs;
    late List<GlobalKey<NavigatorState>> keys;
    await tester.pumpWidget(
      _TabHarness(
        onReady: (t, k) {
          tabs = t;
          keys = k;
        },
      ),
    );
    await tester.pump();
    return (tabs: tabs, keys: keys);
  }

  testWidgets('each tab navigator has a root route', (tester) async {
    final h = await pumpHarness(tester);
    for (var i = 0; i < 3; i++) {
      expect(h.keys[i].currentState, isNotNull);
      expect(h.keys[i].currentState!.canPop(), isFalse);
    }
    expect(find.text('root-0'), findsOneWidget);
  });

  testWidgets('switching tabs does not clear nested stacks', (tester) async {
    final h = await pumpHarness(tester);
    h.keys[1].currentState!.pushNamed('/child');
    await tester.pump();
    expect(h.keys[1].currentState!.canPop(), isTrue);

    h.tabs.onTabSelected(2);
    await tester.pump();
    expect(h.tabs.currentIndex, 2);
    expect(h.keys[1].currentState!.canPop(), isTrue);

    h.tabs.onTabSelected(1);
    await tester.pump();
    expect(find.text('child'), findsOneWidget);
  });

  testWidgets('re-selecting active tab returns to its root', (tester) async {
    final h = await pumpHarness(tester);
    h.keys[0].currentState!.pushNamed('/child');
    await tester.pump();
    expect(find.text('child'), findsOneWidget);

    h.tabs.onTabSelected(0);
    await tester.pump();
    expect(find.text('root-0'), findsOneWidget);
    expect(h.keys[0].currentState!.canPop(), isFalse);
  });

  testWidgets('re-selecting active root tab does not crash', (tester) async {
    final h = await pumpHarness(tester);
    h.tabs.onTabSelected(0);
    h.tabs.onTabSelected(0);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(h.keys[0].currentState!.canPop(), isFalse);
  });

  testWidgets('rapid 20 tab switches keep non-empty histories', (tester) async {
    final h = await pumpHarness(tester);
    for (var n = 0; n < 20; n++) {
      h.tabs.onTabSelected(n % 3);
      await tester.pump();
    }
    for (var i = 0; i < 3; i++) {
      final nav = h.keys[i].currentState!;
      if (nav.canPop()) {
        nav.popUntil((r) => r.isFirst);
      }
      expect(nav.canPop(), isFalse);
    }
  });

  testWidgets('back on nested route pops only nested route', (tester) async {
    final h = await pumpHarness(tester);
    h.keys[0].currentState!.pushNamed('/child');
    await tester.pump();

    final shouldExit = await h.tabs.handleSystemBack();
    await tester.pump();
    expect(shouldExit, isFalse);
    expect(find.text('root-0'), findsOneWidget);
  });

  testWidgets('back on non-home root switches to home', (tester) async {
    final h = await pumpHarness(tester);
    h.tabs.onTabSelected(2);
    await tester.pump();
    expect(h.tabs.currentIndex, 2);

    final shouldExit = await h.tabs.handleSystemBack();
    expect(shouldExit, isFalse);
    expect(h.tabs.currentIndex, 0);
  });

  testWidgets('back on home root requests exit', (tester) async {
    final h = await pumpHarness(tester);
    expect(await h.tabs.handleSystemBack(), isTrue);
  });

  testWidgets('root route remains intact after tab changes', (tester) async {
    final h = await pumpHarness(tester);

    h.tabs.onTabSelected(1);
    await tester.pump();
    h.tabs.onTabSelected(0);
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('root-0'), findsOneWidget);
    expect(h.keys[0].currentState!.canPop(), isFalse);
  });

  testWidgets('safe popActiveTabSafely never removes root', (tester) async {
    final h = await pumpHarness(tester);
    h.tabs.popActiveTabSafely();
    h.tabs.popActiveTabSafely();
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('root-0'), findsOneWidget);
    expect(h.keys[0].currentState!.canPop(), isFalse);
  });

  testWidgets('pause → resume does not change navigation', (tester) async {
    final h = await pumpHarness(tester);
    h.tabs.onTabSelected(1);
    await tester.pump();
    h.keys[1].currentState!.pushNamed('/child');
    await tester.pump();

    h.tabs.updateLifecycle(AppLifecycleState.paused);
    h.tabs.updateLifecycle(AppLifecycleState.resumed);

    expect(h.tabs.currentIndex, 1);
    expect(h.keys[1].currentState!.canPop(), isTrue);
    expect(find.text('child'), findsOneWidget);
  });

  testWidgets('navigator keys stay identical after rebuild', (tester) async {
    final h = await pumpHarness(tester);
    final before = List<GlobalKey<NavigatorState>>.from(h.keys);
    h.tabs.onTabSelected(1);
    await tester.pump();
    h.tabs.onTabSelected(0);
    await tester.pump();
    expect(identical(h.keys[0], before[0]), isTrue);
    expect(identical(h.keys[1], before[1]), isTrue);
    expect(identical(h.keys[2], before[2]), isTrue);
  });

  testWidgets('learning → nested → pause → resume → Home does not crash', (
    tester,
  ) async {
    final h = await pumpHarness(tester);

    h.tabs.onTabSelected(2);
    await tester.pump();
    h.keys[2].currentState!.pushNamed('/child');
    await tester.pump();
    expect(find.text('child'), findsOneWidget);

    h.tabs.updateLifecycle(AppLifecycleState.inactive);
    h.tabs.updateLifecycle(AppLifecycleState.paused);
    await tester.pump(const Duration(milliseconds: 16));
    h.tabs.updateLifecycle(AppLifecycleState.resumed);
    await tester.pump();

    h.tabs.onTabSelected(0);
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(h.tabs.currentIndex, 0);
    expect(find.text('root-0'), findsOneWidget);
    expect(h.keys[0].currentState!.canPop(), isFalse);
    expect(h.keys[2].currentState!.canPop(), isTrue);
  });

  testWidgets('NavigatorPopHandler uses safe pop and keeps root', (
    tester,
  ) async {
    final keys = List.generate(2, (_) => GlobalKey<NavigatorState>());
    var index = 0;
    late final TabNavigationController tabs;
    tabs = TabNavigationController(
      navigatorKeys: keys,
      homeIndex: 0,
      currentIndex: () => index,
      setCurrentIndex: (i) => index = i,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: IndexedStack(
                index: index,
                children: [
                  for (var i = 0; i < 2; i++)
                    NavigatorPopHandler<void>(
                      enabled: index == i,
                      onPopWithResult: (_) => tabs.popActiveTabSafely(),
                      child: Navigator(
                        key: keys[i],
                        onGenerateRoute: (settings) {
                          if (settings.name == '/child') {
                            return MaterialPageRoute<void>(
                              settings: settings,
                              builder:
                                  (_) => const Scaffold(body: Text('nested')),
                            );
                          }
                          return MaterialPageRoute<void>(
                            settings: settings,
                            builder: (_) => Scaffold(body: Text('tab-$i')),
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();

    keys[0].currentState!.pushNamed('/child');
    await tester.pump();
    tabs.popActiveTabSafely();
    await tester.pump();
    tabs.popActiveTabSafely();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('tab-0'), findsOneWidget);
  });
}
