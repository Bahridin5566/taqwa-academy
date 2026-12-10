import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_notification_settings.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_time_adjustments.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/prayer_times_l10n.dart';

class PrayerTimesSettingsScreen extends StatefulWidget {
  const PrayerTimesSettingsScreen({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<PrayerTimesSettingsScreen> createState() =>
      _PrayerTimesSettingsScreenState();
}

class _PrayerTimesSettingsScreenState extends State<PrayerTimesSettingsScreen> {
  late PrayerTimeAdjustments _adjustments;
  late PrayerNotificationSettings _notifications;
  bool? _permissionGranted;

  @override
  void initState() {
    super.initState();
    final service = widget.deps.prayerTimesService;
    _adjustments = service.adjustments;
    _notifications = service.notificationSettings;
    _loadPermission();
  }

  Future<void> _loadPermission() async {
    final granted =
        await widget.deps.prayerTimesService.notifications.hasPermission();
    if (mounted) setState(() => _permissionGranted = granted);
  }

  Future<void> _saveAdjustments() async {
    await widget.deps.prayerTimesService.saveAdjustments(_adjustments);
  }

  Future<void> _saveNotifications() async {
    if (_notifications.masterEnabled) {
      final granted =
          await widget.deps.prayerTimesService.notifications
              .requestPermission();
      if (!granted && mounted) {
        setState(() {
          _notifications = _notifications.copyWith(masterEnabled: false);
          _permissionGranted = false;
        });
        await widget.deps.prayerTimesService.saveNotificationSettings(
          _notifications,
        );
        return;
      }
      if (mounted) setState(() => _permissionGranted = granted);
    }
    await widget.deps.prayerTimesService.saveNotificationSettings(
      _notifications,
    );
    await widget.deps.prayerTimesService.ensureNotificationsIfPermitted();
  }

  Future<void> _resetAdjustments() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(l10n.prayerResetAdjustmentsTitle),
            content: Text(l10n.prayerResetAdjustmentsMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.prayerResetAdjustmentsConfirm),
              ),
            ],
          ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _adjustments = const PrayerTimeAdjustments());
    await widget.deps.prayerTimesService.resetAdjustments();
  }

  int _adjustmentFor(PrayerName name) => _adjustments.forPrayer(name);

  void _setAdjustment(PrayerName name, int value) {
    setState(() {
      _adjustments = switch (name) {
        PrayerName.fajr => _adjustments.copyWith(
          fajr: PrayerTimeAdjustments.clamp(value),
        ),
        PrayerName.dhuhr => _adjustments.copyWith(
          dhuhr: PrayerTimeAdjustments.clamp(value),
        ),
        PrayerName.asr => _adjustments.copyWith(
          asr: PrayerTimeAdjustments.clamp(value),
        ),
        PrayerName.maghrib => _adjustments.copyWith(
          maghrib: PrayerTimeAdjustments.clamp(value),
        ),
        PrayerName.isha => _adjustments.copyWith(
          isha: PrayerTimeAdjustments.clamp(value),
        ),
        PrayerName.sunrise => _adjustments,
      };
    });
    _saveAdjustments();
  }

  PrayerNotificationPreference _prefFor(PrayerName name) =>
      _notifications.forPrayer(name);

  void _updatePref(PrayerName name, PrayerNotificationPreference pref) {
    setState(() {
      _notifications = switch (name) {
        PrayerName.fajr => _notifications.copyWith(fajr: pref),
        PrayerName.dhuhr => _notifications.copyWith(dhuhr: pref),
        PrayerName.asr => _notifications.copyWith(asr: pref),
        PrayerName.maghrib => _notifications.copyWith(maghrib: pref),
        PrayerName.isha => _notifications.copyWith(isha: pref),
        PrayerName.sunrise => _notifications,
      };
    });
    _saveNotifications();
  }

  String _offsetLabel(AppLocalizations l10n, PrayerNotificationOffset offset) {
    return switch (offset) {
      PrayerNotificationOffset.atTime => l10n.prayerNotificationAtTime,
      PrayerNotificationOffset.before5 => l10n.prayerNotificationBefore5,
      PrayerNotificationOffset.before10 => l10n.prayerNotificationBefore10,
      PrayerNotificationOffset.before15 => l10n.prayerNotificationBefore15,
    };
  }

  String? _permissionLabel(AppLocalizations l10n) {
    if (_permissionGranted == null) return null;
    return _permissionGranted!
        ? l10n.prayerNotificationPermissionAllowed
        : l10n.prayerNotificationPermissionDenied;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.prayerSettingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            l10n.prayerMethodDefaultNote,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Text(l10n.prayerMethodMuslimWorldLeague),
          const SizedBox(height: 24),
          Text(
            l10n.prayerAdjustmentsSection,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          ...PrayerName.worshipPrayers.map(
            (name) => _AdjustmentSlider(
              label: l10n.prayerName(name),
              value: _adjustmentFor(name),
              onChanged: (v) => _setAdjustment(name, v.round()),
            ),
          ),
          OutlinedButton(
            onPressed: _resetAdjustments,
            child: Text(l10n.prayerResetAdjustments),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.prayerNotificationsSection,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SwitchListTile(
            title: Text(l10n.prayerNotificationsMaster),
            subtitle: Text(l10n.prayerNotificationsMasterDesc),
            value: _notifications.masterEnabled,
            onChanged: (v) {
              setState(
                () =>
                    _notifications = _notifications.copyWith(masterEnabled: v),
              );
              _saveNotifications();
            },
          ),
          if (_permissionLabel(l10n) != null)
            Text(
              _permissionLabel(l10n)!,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          if (_permissionGranted == false) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed:
                  () =>
                      widget.deps.prayerTimesService.notifications
                          .openSystemSettings(),
              child: Text(l10n.prayerNotificationOpenSettings),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            l10n.prayerNotificationDelayWarning,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          ...PrayerName.worshipPrayers.map((name) {
            final pref = _prefFor(name);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  title: Text(l10n.prayerName(name)),
                  value: pref.enabled && _notifications.masterEnabled,
                  onChanged:
                      _notifications.masterEnabled
                          ? (v) => _updatePref(name, pref.copyWith(enabled: v))
                          : null,
                ),
                if (pref.enabled && _notifications.masterEnabled)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: DropdownButtonFormField<PrayerNotificationOffset>(
                      value: pref.offset,
                      decoration: InputDecoration(
                        labelText: l10n.prayerNotificationAtTime,
                      ),
                      items:
                          PrayerNotificationOffset.values
                              .map(
                                (o) => DropdownMenuItem(
                                  value: o,
                                  child: Text(_offsetLabel(l10n, o)),
                                ),
                              )
                              .toList(),
                      onChanged:
                          (o) =>
                              o == null
                                  ? null
                                  : _updatePref(name, pref.copyWith(offset: o)),
                    ),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _AdjustmentSlider extends StatelessWidget {
  const _AdjustmentSlider({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${value >= 0 ? '+$value' : value}'),
        Slider(
          min: PrayerTimeAdjustments.minMinutes.toDouble(),
          max: PrayerTimeAdjustments.maxMinutes.toDouble(),
          divisions:
              PrayerTimeAdjustments.maxMinutes -
              PrayerTimeAdjustments.minMinutes,
          value: value.toDouble(),
          label: '$value',
          onChanged: onChanged,
        ),
      ],
    );
  }
}
