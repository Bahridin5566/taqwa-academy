import 'package:flutter/foundation.dart';

/// Debug-only helpers for accelerating the 7-day practice cycle.
abstract final class DevelopmentPathDateHelper {
  static int debugDayOffset = 0;

  static bool get debugAccelerationEnabled => kDebugMode;

  static String todayKey() {
    final now = DateTime.now().add(Duration(days: debugDayOffset));
    return _dateKey(now);
  }

  static String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static int dayNumberFromStart(String? startDate) {
    if (startDate == null) return 0;
    final start = DateTime.parse('${startDate}T00:00:00');
    final today = DateTime.now().add(Duration(days: debugDayOffset));
    final diff = today.difference(start).inDays + 1;
    return diff.clamp(1, 999);
  }

  static bool isPracticePeriodComplete({
    required String? startDate,
    required int durationDays,
    required int markedDays,
  }) {
    if (startDate == null) return false;
    final dayNumber = dayNumberFromStart(startDate);
    return markedDays >= durationDays || dayNumber > durationDays;
  }

  static void debugAdvanceDay() {
    if (!debugAccelerationEnabled) return;
    debugDayOffset++;
  }

  static void debugResetDayOffset() {
    debugDayOffset = 0;
  }
}
