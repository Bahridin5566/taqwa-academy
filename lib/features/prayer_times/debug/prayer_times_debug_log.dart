import 'package:flutter/foundation.dart';

/// Debug-only prayer times diagnostics (not shown to users).
abstract final class PrayerTimesDebugLog {
  static void log(String message) {
    if (kDebugMode) {
      debugPrint('[PrayerTimes] $message');
    }
  }

  static void section(String title) {
    log('--- $title ---');
  }
}
