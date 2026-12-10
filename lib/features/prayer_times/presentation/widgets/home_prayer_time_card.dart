import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_location_display.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_timezone_utils.dart';
import 'package:taqwa_academy/features/prayer_times/domain/current_prayer_state.dart';
import 'package:taqwa_academy/features/prayer_times/domain/daily_prayer_schedule.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_period_type.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_rakaat_structure.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/prayer_rakaat_display.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/prayer_times_l10n.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/widgets/prayer_countdown_view.dart';

class HomePrayerTimeCard extends StatelessWidget {
  const HomePrayerTimeCard({
    super.key,
    required this.service,
    required this.l10n,
    this.onSetupLocation,
  });

  final PrayerTimesService service;
  final AppLocalizations l10n;
  final VoidCallback? onSetupLocation;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final snapshot = service.snapshot();
    final locale = Localizations.localeOf(context);
    final clock = const PrayerClock();

    if (snapshot == null) {
      return _EmptyCard(l10n: l10n, onSetup: onSetupLocation);
    }

    final state = snapshot.currentState;
    final tzId = snapshot.location.timezoneId;
    final nowUtc = clock.nowUtc;
    final inKaraha = _isInKaraha(snapshot.today, nowUtc);
    final locationLabel = PrayerLocationDisplay.locationLabelFor(
      snapshot.location,
      locale,
    );
    final currentStructure =
        state.isInPrayerPeriod && state.currentPrayer != null && !inKaraha
            ? PrayerRakaatRegistry.forPrayer(state.currentPrayer!)
            : null;
    final periodRange = _worshipPeriodRange(snapshot, state, inKaraha);
    final muted = GoogleFonts.sourceSerif4(
      color: AppColors.textMuted,
      fontSize: 15,
    );
    final currentLabel = GoogleFonts.merriweather(
      color: AppColors.primaryDark,
      fontSize: 16,
      fontWeight: FontWeight.w600,
    );
    final periodTime = GoogleFonts.merriweather(
      color: AppColors.primaryDark,
      fontSize: 21,
      fontWeight: FontWeight.w700,
    );
    final rakaatCaption = GoogleFonts.sourceSerif4(
      color: AppColors.textSubtle,
      fontSize: 13,
    );

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.divider),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.mosque_outlined,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    locationLabel,
                    style: GoogleFonts.sourceSerif4(
                      color: AppColors.textMuted,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (state.isInPrayerPeriod &&
                state.currentPrayer != null &&
                !inKaraha) ...[
              Text(
                l10n.prayerCardNow(l10n.prayerName(state.currentPrayer!)),
                style: currentLabel,
              ),
              if (periodRange != null) ...[
                const SizedBox(height: 3),
                Text(
                  '${formatTimeHm(periodRange.$1, tzId)}–${formatTimeHm(periodRange.$2, tzId)}',
                  style: periodTime,
                ),
              ],
              if (currentStructure != null) ...[
                const SizedBox(height: 4),
                Text(
                  formatRakaatStructureShort(l10n, currentStructure),
                  style: rakaatCaption,
                ),
              ],
              const SizedBox(height: 10),
            ],
            Text(
              l10n.prayerCardNextPrayer,
              style: GoogleFonts.merriweather(
                color: AppColors.primaryDark,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${l10n.prayerName(state.nextPrayer)} — ${formatTimeHm(state.nextPrayerTime, tzId)}',
              style: GoogleFonts.merriweather(
                color: AppColors.primaryDark,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(formatCountdownLabel(l10n, state, clock), style: muted),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed:
                    () =>
                        Navigator.of(context).pushNamed(AppRoutes.prayerTimes),
                child: Text(l10n.prayerCardSchedule),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

bool _isInKaraha(DailyPrayerSchedule today, DateTime nowUtc) {
  for (final interval in today.intervals) {
    if (!interval.type.isKaraha) continue;
    if (interval.unavailableReasonKey != null) continue;
    if (interval.containsInstantUtc(nowUtc)) return true;
  }
  return false;
}

(DateTime, DateTime)? _worshipPeriodRange(
  PrayerTimesSnapshot snapshot,
  CurrentPrayerState state,
  bool inKaraha,
) {
  if (inKaraha || !state.isInPrayerPeriod || state.currentPrayer == null) {
    return null;
  }
  final type = switch (state.currentPrayer!) {
    PrayerName.fajr => PrayerPeriodType.fajr,
    PrayerName.dhuhr => PrayerPeriodType.dhuhr,
    PrayerName.asr => PrayerPeriodType.asr,
    PrayerName.maghrib => PrayerPeriodType.maghrib,
    PrayerName.isha => PrayerPeriodType.isha,
    PrayerName.sunrise => null,
  };
  if (type == null) return null;
  final interval = snapshot.today.intervalForType(type);
  if (interval == null) return null;
  return (interval.startInstantUtc, interval.endInstantUtc);
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.l10n, this.onSetup});

  final AppLocalizations l10n;
  final VoidCallback? onSetup;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.prayerNoLocationTitle,
              style: GoogleFonts.merriweather(
                color: AppColors.primaryDark,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.prayerNoLocationMessage,
              style: GoogleFonts.sourceSerif4(
                color: AppColors.textMuted,
                fontSize: 15,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 12),
            if (onSetup != null)
              FilledButton(
                onPressed: onSetup,
                child: Text(l10n.prayerSelectCity),
              ),
          ],
        ),
      ),
    );
  }
}
