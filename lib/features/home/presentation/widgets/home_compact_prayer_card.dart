import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/theme/app_palette.dart';
import 'package:taqwa_academy/features/home/presentation/widgets/home_card_shell.dart';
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

class HomeCompactPrayerCard extends StatelessWidget {
  const HomeCompactPrayerCard({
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
      builder: (context, _) {
        final snapshot = service.snapshot();
        if (snapshot == null) {
          return _EmptyPrayerCard(
            l10n: l10n,
            onSetup: onSetupLocation,
          );
        }
        return _CompactPrayerContent(snapshot: snapshot, l10n: l10n);
      },
    );
  }
}

class _CompactPrayerContent extends StatelessWidget {
  const _CompactPrayerContent({
    required this.snapshot,
    required this.l10n,
  });

  final PrayerTimesSnapshot snapshot;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final locale = Localizations.localeOf(context);
    final clock = const PrayerClock();
    final state = snapshot.currentState;
    final tzId = snapshot.location.timezoneId;
    final inKaraha = _isInKaraha(snapshot.today, clock.nowUtc);
    final locationLabel = PrayerLocationDisplay.locationLabelFor(
      snapshot.location,
      locale,
    );
    final currentStructure =
        state.isInPrayerPeriod && state.currentPrayer != null && !inKaraha
            ? PrayerRakaatRegistry.forPrayer(state.currentPrayer!)
            : null;
    final currentRakaatLabel =
        currentStructure != null
            ? formatRakaatStructureShort(l10n, currentStructure)
            : null;

    return HomeCardShell(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: palette.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.mosque_outlined, color: palette.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.homePrayerToday,
                      style: GoogleFonts.merriweather(
                        color: palette.primaryDark,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      locationLabel,
                      style: GoogleFonts.sourceSerif4(
                        color: palette.textMuted,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (state.isInPrayerPeriod &&
              state.currentPrayer != null &&
              !inKaraha)
            _PrayerHighlightTile(
              label: l10n.prayerCardNow(l10n.prayerName(state.currentPrayer!)),
              time: _currentPeriodLabel(snapshot, state, inKaraha, tzId),
              subtitle: currentRakaatLabel,
              accent: palette.primary,
              isPrimary: true,
            ),
          if (state.isInPrayerPeriod &&
              state.currentPrayer != null &&
              !inKaraha)
            const SizedBox(height: 10),
          _PrayerHighlightTile(
            label: l10n.prayerCardNextPrayer,
            time:
                '${l10n.prayerName(state.nextPrayer)} — ${formatTimeHm(state.nextPrayerTime, tzId)}',
            subtitle: formatCountdownLabel(l10n, state, clock),
            accent: palette.accent,
            isPrimary: !state.isInPrayerPeriod || inKaraha,
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed:
                  () => Navigator.of(context).pushNamed(AppRoutes.prayerTimes),
              child: Text(l10n.prayerCardSchedule),
            ),
          ),
        ],
      ),
    );
  }

  String _currentPeriodLabel(
    PrayerTimesSnapshot snapshot,
    CurrentPrayerState state,
    bool inKaraha,
    String tzId,
  ) {
    if (inKaraha || !state.isInPrayerPeriod || state.currentPrayer == null) {
      return '';
    }
    final type = switch (state.currentPrayer!) {
      PrayerName.fajr => PrayerPeriodType.fajr,
      PrayerName.dhuhr => PrayerPeriodType.dhuhr,
      PrayerName.asr => PrayerPeriodType.asr,
      PrayerName.maghrib => PrayerPeriodType.maghrib,
      PrayerName.isha => PrayerPeriodType.isha,
      PrayerName.sunrise => null,
    };
    if (type == null) return '';
    final interval = snapshot.today.intervalForType(type);
    if (interval == null) return '';
    return '${formatTimeHm(interval.startInstantUtc, tzId)}–${formatTimeHm(interval.endInstantUtc, tzId)}';
  }
}

class _PrayerHighlightTile extends StatelessWidget {
  const _PrayerHighlightTile({
    required this.label,
    required this.time,
    required this.accent,
    required this.isPrimary,
    this.subtitle,
  });

  final String label;
  final String time;
  final String? subtitle;
  final Color accent;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color:
            isPrimary
                ? accent.withValues(alpha: 0.12)
                : palette.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPrimary ? accent.withValues(alpha: 0.35) : palette.divider,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.sourceSerif4(
              color: palette.textMuted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            time,
            style: GoogleFonts.merriweather(
              color: palette.primaryDark,
              fontSize: isPrimary ? 19 : 17,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: GoogleFonts.sourceSerif4(
                color: palette.textSubtle,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyPrayerCard extends StatelessWidget {
  const _EmptyPrayerCard({required this.l10n, this.onSetup});

  final AppLocalizations l10n;
  final VoidCallback? onSetup;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return HomeCardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.prayerNoLocationTitle,
            style: GoogleFonts.merriweather(
              color: palette.primaryDark,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.prayerNoLocationMessage,
            style: GoogleFonts.sourceSerif4(
              color: palette.textMuted,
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
