import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// Time-of-day greeting for the home header (localized via [l10n]).
String homeGreetingForTime(AppLocalizations l10n, DateTime now) {
  final hour = now.hour;
  if (hour >= 5 && hour < 12) return l10n.homeGreetingMorning;
  if (hour >= 12 && hour < 17) return l10n.homeGreetingAfternoon;
  if (hour >= 17 && hour < 22) return l10n.homeGreetingEvening;
  return l10n.homeGreetingNight;
}
