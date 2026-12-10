import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/home/presentation/widgets/home_greeting.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('homeGreetingForTime', () {
    late AppLocalizations l10n;

    setUpAll(() async {
      l10n = await AppLocalizations.delegate.load(const Locale('ru'));
    });

    test('returns morning greeting before noon', () {
      expect(
        homeGreetingForTime(l10n, DateTime(2026, 7, 16, 8)),
        l10n.homeGreetingMorning,
      );
    });

    test('returns afternoon greeting midday', () {
      expect(
        homeGreetingForTime(l10n, DateTime(2026, 7, 16, 14)),
        l10n.homeGreetingAfternoon,
      );
    });

    test('returns evening greeting after 17', () {
      expect(
        homeGreetingForTime(l10n, DateTime(2026, 7, 16, 19)),
        l10n.homeGreetingEvening,
      );
    });

    test('returns night greeting late hours', () {
      expect(
        homeGreetingForTime(l10n, DateTime(2026, 7, 16, 23)),
        l10n.homeGreetingNight,
      );
    });
  });
}
