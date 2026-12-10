import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/l10n/intl_locale_resolver.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_location_display.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_timezone_utils.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/prayer_times_l10n.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_period_type.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/widgets/prayer_countdown_view.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/widgets/prayer_schedule_table.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/widgets/prayer_source_info.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/widgets/prayer_time_row.dart';

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final service = widget.deps.prayerTimesService;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final snapshot = service.snapshot();
        if (snapshot == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.prayerTimesScreenTitle)),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l10n.prayerNoLocationMessage),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed:
                          () => Navigator.of(
                            context,
                          ).pushNamed(AppRoutes.prayerLocation),
                      child: Text(l10n.prayerSelectCity),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return _ScheduleBody(deps: widget.deps, snapshot: snapshot);
      },
    );
  }
}

class _ScheduleBody extends StatelessWidget {
  const _ScheduleBody({required this.deps, required this.snapshot});

  final AppDependencies deps;
  final PrayerTimesSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context);
    final service = deps.prayerTimesService;
    final state = snapshot.currentState;
    final tzId = snapshot.location.timezoneId;
    final dateFormat = IntlLocaleResolver.yMMMMd(locale);
    final today = snapshot.today;
    final clock = const PrayerClock();
    final nowLocal = clock.nowInLocation(tzId);
    final locationLabel = PrayerLocationDisplay.locationLabelFor(
      snapshot.location,
      locale,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.prayerTimesScreenTitle)),
      body: RefreshIndicator(
        onRefresh: () => service.refreshSchedules(forceOfficialRefresh: true),
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text(
              dateFormat.format(nowLocal),
              style: GoogleFonts.merriweather(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              locationLabel,
              style: GoogleFonts.sourceSerif4(color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            _InfoTile(
              label: l10n.prayerTimesCurrentPrayer,
              value:
                  state.isInPrayerPeriod && state.currentPrayer != null
                      ? l10n.prayerName(state.currentPrayer!)
                      : l10n.prayerName(state.nextPrayer),
            ),
            _InfoTile(
              label: l10n.prayerTimesNextPrayer,
              value:
                  '${l10n.prayerName(state.nextPrayer)} — ${formatTimeHm(state.nextPrayerTime, tzId)}',
            ),
            Text(
              formatCountdownLabel(l10n, state, clock),
              style: GoogleFonts.sourceSerif4(color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            if (today.intervals.isNotEmpty)
              PrayerScheduleTable(
                intervals: today.intervals,
                timezoneId: tzId,
                l10n: l10n,
                highlightedType:
                    state.isInPrayerPeriod && state.currentPrayer != null
                        ? _periodForPrayer(state.currentPrayer!)
                        : null,
              )
            else
              ...PrayerName.displayOrder.map((name) {
                final entry = today.entryFor(name)!;
                final highlighted =
                    state.isInPrayerPeriod && state.currentPrayer == name;
                return PrayerTimeRow(
                  entry: entry,
                  timezoneId: tzId,
                  l10n: l10n,
                  highlighted: highlighted,
                  showSunriseNote: true,
                );
              }),
            const SizedBox(height: 12),
            PrayerSourceInfo(
              l10n: l10n,
              locale: locale,
              metadata: snapshot.metadata,
            ),
            if (snapshot.adjustments.hasAny &&
                !(snapshot.metadata?.hasUserAdjustments ?? false))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.prayerAdjustmentsApplied,
                  style: GoogleFonts.sourceSerif4(
                    color: AppColors.textMuted,
                    fontSize: 14,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.prayerLocationUpdated(
                  IntlLocaleResolver.yMMMd(
                    locale,
                  ).format(snapshot.location.updatedAt),
                ),
                style: GoogleFonts.sourceSerif4(
                  color: AppColors.textMuted,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed:
                  () =>
                      Navigator.of(context).pushNamed(AppRoutes.prayerLocation),
              child: Text(l10n.prayerChangeLocation),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed:
                  () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.prayerTimesSettings),
              child: Text(l10n.prayerCalculationSettings),
            ),
          ],
        ),
      ),
    );
  }
}

PrayerPeriodType? _periodForPrayer(PrayerName name) {
  return switch (name) {
    PrayerName.fajr => PrayerPeriodType.fajr,
    PrayerName.dhuhr => PrayerPeriodType.dhuhr,
    PrayerName.asr => PrayerPeriodType.asr,
    PrayerName.maghrib => PrayerPeriodType.maghrib,
    PrayerName.isha => PrayerPeriodType.isha,
    PrayerName.sunrise => null,
  };
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: GoogleFonts.sourceSerif4(color: AppColors.textMuted),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.merriweather(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
