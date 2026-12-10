import 'package:flutter/material.dart';

/// Wraps a tab's navigation stack with its own [Navigator].
class TabNavigator extends StatelessWidget {
  const TabNavigator({
    super.key,
    required this.navigatorKey,
    required this.onGenerateRoute,
    this.initialRoute = '/',
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final Route<dynamic> Function(RouteSettings settings) onGenerateRoute;
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      initialRoute: initialRoute,
      onGenerateRoute: onGenerateRoute,
    );
  }
}
