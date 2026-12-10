import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Configures Android edge-to-edge without deprecated bar-color APIs.
///
/// On Android 15+, [Window.setStatusBarColor] / [Window.setNavigationBarColor]
/// are deprecated. Native [EdgeToEdge.enable] handles bar appearance; Flutter
/// only sets icon brightness / contrast flags.
Future<void> configureAndroidEdgeToEdge() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    return;
  }

  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  const style = SystemUiOverlayStyle(
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemStatusBarContrastEnforced: false,
    systemNavigationBarContrastEnforced: false,
  );

  SystemChrome.setSystemUIOverlayStyle(style);
}
