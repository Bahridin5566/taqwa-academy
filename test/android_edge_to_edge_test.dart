import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/standards_test_helpers.dart';

void main() {
  group('Android 15/16 edge-to-edge', () {
    test('MainActivity disables decor fitting system windows', () {
      final source = File(
        'android/app/src/main/kotlin/com/taqwaacademy/app/MainActivity.kt',
      ).readAsStringSync();
      expect(source.contains('WindowCompat.setDecorFitsSystemWindows(window, false)'), isTrue);
      expect(source.contains('windowOptOutEdgeToEdgeEnforcement'), isFalse);
    });

    test('Android themes use transparent system bars', () {
      final root = projectRoot();
      for (final path in [
        '$root/android/app/src/main/res/values/styles.xml',
        '$root/android/app/src/main/res/values-night/styles.xml',
      ]) {
        final source = File(path).readAsStringSync();
        expect(source.contains('android:statusBarColor'), isTrue);
        expect(source.contains('@android:color/transparent'), isTrue);
        expect(source.contains('android:navigationBarColor'), isTrue);
        expect(source.contains('android:windowDrawsSystemBarBackgrounds'), isTrue);
      }
    });

    test('Flutter entry enables edge-to-edge mode on Android', () {
      final mainSource = File('lib/main.dart').readAsStringSync();
      final helperSource =
          File('lib/core/platform/android_edge_to_edge.dart').readAsStringSync();

      expect(mainSource.contains('configureAndroidEdgeToEdge'), isTrue);
      expect(helperSource.contains('SystemUiMode.edgeToEdge'), isTrue);
      expect(helperSource.contains('setStatusBarColor'), isFalse);
      expect(helperSource.contains('setNavigationBarColor'), isFalse);
    });

    test('App theme keeps transparent system overlay styles', () {
      final source = File('lib/core/theme/app_theme.dart').readAsStringSync();
      expect(source.contains('statusBarColor: Colors.transparent'), isTrue);
      expect(source.contains('systemNavigationBarColor: Colors.transparent'), isTrue);
    });
  });
}
