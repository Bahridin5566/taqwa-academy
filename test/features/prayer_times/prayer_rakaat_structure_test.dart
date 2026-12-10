import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_rakaat_structure.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/prayer_rakaat_display.dart';

void main() {
  group('PrayerRakaatRegistry counts', () {
    test('Бомдод показывает 2 + 2', () {
      final structure = PrayerRakaatRegistry.forPrayer(PrayerName.fajr)!;
      expect(structure.parts.map((p) => p.count).toList(), [2, 2]);
      expect(structure.parts.map((p) => p.type).toList(), [
        PrayerRakaatType.sunnah,
        PrayerRakaatType.fard,
      ]);
    });

    test('Пешин показывает 4 + 4 + 2', () {
      final structure = PrayerRakaatRegistry.forPrayer(PrayerName.dhuhr)!;
      expect(structure.parts.map((p) => p.count).toList(), [4, 4, 2]);
      expect(structure.parts.map((p) => p.type).toList(), [
        PrayerRakaatType.sunnah,
        PrayerRakaatType.fard,
        PrayerRakaatType.sunnah,
      ]);
    });

    test('Аср показывает только 4 фарз', () {
      final structure = PrayerRakaatRegistry.forPrayer(PrayerName.asr)!;
      expect(structure.parts, hasLength(1));
      expect(structure.parts.single.count, 4);
      expect(structure.parts.single.type, PrayerRakaatType.fard);
      expect(
        structure.parts.any((p) => p.type == PrayerRakaatType.sunnah),
        isFalse,
      );
    });

    test('Шом показывает 3 + 2', () {
      final structure = PrayerRakaatRegistry.forPrayer(PrayerName.maghrib)!;
      expect(structure.parts.map((p) => p.count).toList(), [3, 2]);
      expect(structure.parts.map((p) => p.type).toList(), [
        PrayerRakaatType.fard,
        PrayerRakaatType.sunnah,
      ]);
    });

    test('Хуфтан показывает 4 + 2 + 3', () {
      final structure = PrayerRakaatRegistry.forPrayer(PrayerName.isha)!;
      expect(structure.parts.map((p) => p.count).toList(), [4, 2, 3]);
      expect(structure.parts.map((p) => p.type).toList(), [
        PrayerRakaatType.fard,
        PrayerRakaatType.sunnah,
        PrayerRakaatType.witrWajib,
      ]);
    });

    test('Хуфтан не начинается с 4 суннат', () {
      final structure = PrayerRakaatRegistry.forPrayer(PrayerName.isha)!;
      expect(structure.parts.first.type, PrayerRakaatType.fard);
      expect(structure.parts.first.count, 4);
    });

    test('only three PrayerRakaatType values exist', () {
      expect(PrayerRakaatType.values, [
        PrayerRakaatType.fard,
        PrayerRakaatType.sunnah,
        PrayerRakaatType.witrWajib,
      ]);
    });
  });

  group('PrayerRakaatRegistry tg labels', () {
    late AppLocalizations l10n;

    setUpAll(() async {
      await AppLocalizations.delegate.load(const Locale('tg'));
      l10n = lookupAppLocalizations(const Locale('tg'));
    });

    test('Бомдод: 2 суннат • 2 фарз', () {
      final text = formatRakaatStructureShort(
        l10n,
        PrayerRakaatRegistry.forPrayer(PrayerName.fajr)!,
      );
      expect(text, '2 суннат • 2 фарз');
    });

    test('Пешин: 4 суннат • 4 фарз • 2 суннат', () {
      final text = formatRakaatStructureShort(
        l10n,
        PrayerRakaatRegistry.forPrayer(PrayerName.dhuhr)!,
      );
      expect(text, '4 суннат • 4 фарз • 2 суннат');
    });

    test('Аср: 4 фарз', () {
      final text = formatRakaatStructureShort(
        l10n,
        PrayerRakaatRegistry.forPrayer(PrayerName.asr)!,
      );
      expect(text, '4 фарз');
      expect(text, isNot(contains('суннат')));
    });

    test('Шом: 3 фарз • 2 суннат', () {
      final text = formatRakaatStructureShort(
        l10n,
        PrayerRakaatRegistry.forPrayer(PrayerName.maghrib)!,
      );
      expect(text, '3 фарз • 2 суннат');
    });

    test('Хуфтан: 4 фарз • 2 суннат • 3 витри воҷиб', () {
      final text = formatRakaatStructureShort(
        l10n,
        PrayerRakaatRegistry.forPrayer(PrayerName.isha)!,
      );
      expect(text, '4 фарз • 2 суннат • 3 витри воҷиб');
      expect(text, isNot(contains('вочиб')));
    });
  });

  group('rakaatStructurePrayer selection', () {
    test('during karaha uses next prayer for structure', () {
      expect(
        rakaatStructurePrayer(
          currentPrayer: PrayerName.asr,
          nextPrayer: PrayerName.maghrib,
          isInKaraha: true,
          isInPrayerPeriod: true,
        ),
        PrayerName.maghrib,
      );
    });

    test('during prayer period uses current prayer', () {
      expect(
        rakaatStructurePrayer(
          currentPrayer: PrayerName.dhuhr,
          nextPrayer: PrayerName.asr,
          isInKaraha: false,
          isInPrayerPeriod: true,
        ),
        PrayerName.dhuhr,
      );
    });
  });
}
