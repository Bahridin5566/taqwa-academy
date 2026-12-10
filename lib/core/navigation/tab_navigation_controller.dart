import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Safe helpers for nested tab [Navigator]s inside [MainShell].
class TabNavigationController {
  TabNavigationController({
    required List<GlobalKey<NavigatorState>> navigatorKeys,
    required this.homeIndex,
    required ValueGetter<int> currentIndex,
    required ValueSetter<int> setCurrentIndex,
    this.debugLabel = 'MainShell',
  }) : _navigatorKeys = navigatorKeys,
       _currentIndex = currentIndex,
       _setCurrentIndex = setCurrentIndex;

  final List<GlobalKey<NavigatorState>> _navigatorKeys;
  final int homeIndex;
  final ValueGetter<int> _currentIndex;
  final ValueSetter<int> _setCurrentIndex;
  final String debugLabel;

  bool _isNavigating = false;
  AppLifecycleState _lifecycleState = AppLifecycleState.resumed;

  int get currentIndex => _currentIndex();
  int get tabCount => _navigatorKeys.length;
  AppLifecycleState get lifecycleState => _lifecycleState;

  void updateLifecycle(AppLifecycleState state) {
    _lifecycleState = state;
    _log('lifecycle', {'state': state.name});
  }

  NavigatorState? navigatorFor(int index) {
    if (index < 0 || index >= _navigatorKeys.length) return null;
    return _navigatorKeys[index].currentState;
  }

  GlobalKey<NavigatorState> keyFor(int index) => _navigatorKeys[index];

  bool canPopTab(int index) {
    final navigator = navigatorFor(index);
    if (navigator == null) return false;
    return navigator.canPop();
  }

  /// Returns to the root route of [index] without removing the root itself.
  void resetTabToRoot(int index) {
    final navigator = navigatorFor(index);
    if (navigator == null) {
      _log('resetTabToRoot', {'index': index, 'navigatorExists': false});
      return;
    }
    if (!navigator.canPop()) {
      _log('resetTabToRoot', {
        'index': index,
        'canPop': false,
        'action': 'noop',
      });
      return;
    }
    _log('resetTabToRoot', {'index': index, 'canPop': true});
    navigator.popUntil((route) => route.isFirst);
  }

  /// Handles bottom-nav selection.
  ///
  /// Switching tabs never mutates another tab's stack.
  /// Re-selecting the active tab only resets that tab to its root.
  void onTabSelected(int index, {VoidCallback? onSelected}) {
    if (_isNavigating) {
      _log('selectTab', {'blocked': true, 'reason': 'busy', 'to': index});
      return;
    }
    if (index < 0 || index >= _navigatorKeys.length) return;

    final from = currentIndex;
    _isNavigating = true;
    try {
      _log('selectTab', {
        'from': from,
        'to': index,
        'lifecycle': _lifecycleState.name,
        'targetCanPop': canPopTab(index),
        'targetNavigatorExists': navigatorFor(index) != null,
      });

      if (index == from) {
        resetTabToRoot(index);
        onSelected?.call();
        return;
      }

      _setCurrentIndex(index);
      onSelected?.call();
    } finally {
      _isNavigating = false;
    }
  }

  /// Nested-tab system back: maybePop active tab, else go Home, else exit.
  ///
  /// Returns `true` when the app should exit.
  Future<bool> handleSystemBack() async {
    if (_isNavigating) return false;
    _isNavigating = true;
    try {
      final index = currentIndex;
      final navigator = navigatorFor(index);
      _log('systemBack', {
        'tab': index,
        'canPop': navigator?.canPop() ?? false,
        'lifecycle': _lifecycleState.name,
      });

      if (navigator != null && await navigator.maybePop()) {
        return false;
      }

      if (index != homeIndex) {
        _setCurrentIndex(homeIndex);
        return false;
      }

      return true;
    } finally {
      _isNavigating = false;
    }
  }

  Future<void> exitAppIfNeeded(bool shouldExit) async {
    if (!shouldExit) return;
    await SystemNavigator.pop();
  }

  /// Safe callback for [NavigatorPopHandler] — never removes the root route.
  void popActiveTabSafely([Object? result]) {
    final navigator = navigatorFor(currentIndex);
    if (navigator == null) return;
    if (!navigator.canPop()) {
      _log('nestedPop', {'skipped': true, 'reason': 'atRoot'});
      return;
    }
    _log('nestedPop', {'canPop': true});
    navigator.pop(result);
  }

  void _log(String action, Map<String, Object?> data) {
    if (!kDebugMode) return;
    final parts = data.entries.map((e) => '${e.key}=${e.value}').join(' ');
    debugPrint('[Navigation] action=$action $parts label=$debugLabel');
  }
}
