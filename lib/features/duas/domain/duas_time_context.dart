import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_service.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';

class DuasTimeContext {
  const DuasTimeContext({required this.activeSlots});

  final Set<DuaTimeSlot> activeSlots;

  bool matches(DuaTimeSlot slot) => activeSlots.contains(slot);
}

DuasTimeContext resolveDuasTimeContext({
  required DateTime now,
  PrayerTimesSnapshot? prayerSnapshot,
}) {
  final slots = <DuaTimeSlot>{};
  final hour = now.hour;

  if (hour >= 5 && hour < 12) {
    slots.add(DuaTimeSlot.morning);
  }
  if (hour >= 17 && hour < 21) {
    slots.add(DuaTimeSlot.evening);
  }
  if (hour >= 21 || hour < 5) {
    slots.add(DuaTimeSlot.night);
  }
  if (hour >= 5 && hour < 10) {
    slots.add(DuaTimeSlot.afterWaking);
  }

  final state = prayerSnapshot?.currentState;
  if (state != null) {
    if (state.isInPrayerPeriod && state.currentPrayer != null) {
      slots.add(DuaTimeSlot.afterPrayer);
    }
    if (state.nextPrayer == PrayerName.maghrib && hour >= 17) {
      slots.add(DuaTimeSlot.evening);
    }
  }

  return DuasTimeContext(activeSlots: slots);
}

String? resolveDuaOfDayItemId({
  required DuasCatalog catalog,
  required DuasTimeContext context,
}) {
  for (final priority in catalog.duaOfDayPriority) {
    if (context.matches(priority.slot)) {
      return priority.itemId;
    }
  }
  return catalog.duaOfDayPriority.isNotEmpty
      ? catalog.duaOfDayPriority.last.itemId
      : null;
}

List<DuaRecommendation> resolveRecommendedNow({
  required DuasCatalog catalog,
  required DuasTimeContext context,
  int limit = 6,
}) {
  final results = <DuaRecommendation>[];
  final seen = <String>{};

  for (final section in catalog.sections) {
    if (section.isFavorites) continue;
    for (final item in section.items) {
      if (results.length >= limit) return results;
      if (seen.contains(item.id)) continue;
      final matches = item.timeSlots.any(context.matches);
      if (!matches) continue;
      seen.add(item.id);
      results.add(
        DuaRecommendation(
          itemId: item.id,
          title: item.title,
          sectionEmoji: section.emoji,
          sectionTitle: section.title,
        ),
      );
    }
  }

  if (results.isEmpty) {
    for (final section in catalog.sections) {
      if (section.isFavorites || section.items.isEmpty) continue;
      final item = section.items.first;
      if (seen.contains(item.id)) continue;
      results.add(
        DuaRecommendation(
          itemId: item.id,
          title: item.title,
          sectionEmoji: section.emoji,
          sectionTitle: section.title,
        ),
      );
      if (results.length >= limit) break;
    }
  }

  return results;
}
