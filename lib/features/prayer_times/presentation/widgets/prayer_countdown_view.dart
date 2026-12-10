import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_clock.dart';
import 'package:taqwa_academy/features/prayer_times/domain/current_prayer_state.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/prayer_times_l10n.dart';

class PrayerCountdownView extends StatelessWidget {
  const PrayerCountdownView({
    super.key,
    required this.targetUtc,
    required this.nowUtc,
    required this.l10n,
    this.style,
  });

  final DateTime targetUtc;
  final DateTime nowUtc;
  final AppLocalizations l10n;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final remaining = PrayerClock.durationUntil(nowUtc, targetUtc);
    final hours = remaining.inHours;
    final minutes = remaining.inMinutes.remainder(60);
    final text = l10n.prayerCountdownHoursMinutes(hours, minutes);

    return Text(
      text,
      style:
          style ??
          GoogleFonts.sourceSerif4(
            color: AppColors.primary,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
    );
  }
}

class PrayerCountdownTicker extends StatefulWidget {
  const PrayerCountdownTicker({
    super.key,
    required this.targetUtc,
    required this.l10n,
    this.clock,
    this.style,
    this.interval = const Duration(seconds: 30),
  });

  final DateTime targetUtc;
  final AppLocalizations l10n;
  final PrayerClock? clock;
  final TextStyle? style;
  final Duration interval;

  @override
  State<PrayerCountdownTicker> createState() => _PrayerCountdownTickerState();
}

class _PrayerCountdownTickerState extends State<PrayerCountdownTicker> {
  Timer? _timer;
  late PrayerClock _clock;

  @override
  void initState() {
    super.initState();
    _clock = widget.clock ?? const PrayerClock();
    _timer = Timer.periodic(widget.interval, (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PrayerCountdownView(
      targetUtc: widget.targetUtc,
      nowUtc: _clock.nowUtc,
      l10n: widget.l10n,
      style: widget.style,
    );
  }
}

String prayerStateHeadline(AppLocalizations l10n, CurrentPrayerState state) {
  if (state.isInPrayerPeriod && state.currentPrayer != null) {
    return l10n.prayerCardCurrentPeriod;
  }
  return l10n.prayerCardNextPrayer;
}

String prayerStatePrayerName(AppLocalizations l10n, CurrentPrayerState state) {
  if (state.isInPrayerPeriod && state.currentPrayer != null) {
    return l10n.prayerName(state.currentPrayer!);
  }
  return l10n.prayerName(state.nextPrayer);
}

String formatCountdownLabel(
  AppLocalizations l10n,
  CurrentPrayerState state,
  PrayerClock clock,
) {
  final target =
      state.isInPrayerPeriod &&
              state.followingPrayer != null &&
              state.followingPrayerTime != null
          ? state.followingPrayerTime!
          : state.nextPrayerTime;
  final prayer =
      state.isInPrayerPeriod &&
              state.followingPrayer != null &&
              state.followingPrayerTime != null
          ? state.followingPrayer!
          : state.nextPrayer;
  final remaining = PrayerClock.durationUntil(clock.nowUtc, target);
  final duration = l10n.prayerCountdownHoursMinutes(
    remaining.inHours,
    remaining.inMinutes.remainder(60),
  );
  return l10n.prayerUntilPrayerStart(l10n.prayerName(prayer), duration);
}
