import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import 'package:taqwa_academy/core/l10n/locale_service.dart';
import 'package:taqwa_academy/features/onboarding/domain/first_run_controller.dart';
import 'package:taqwa_academy/features/onboarding/presentation/language_suggestion_dialog.dart';
import 'package:taqwa_academy/features/onboarding/presentation/location_prompt_sheet.dart';

/// Actions offered when location permission is permanently denied.
enum _PermanentDenialAction { manual, openAppSettings }

/// Actions offered when device location services are disabled.
enum _ServicesDisabledAction { enableLocation, manual }

/// Wraps the app shell and, after the first frame, runs the non-blocking
/// first-run flow: an optional location prompt followed by an optional
/// country-based language suggestion. The [child] (home) is always shown
/// immediately and never blocked by this flow.
class FirstRunGate extends StatefulWidget {
  const FirstRunGate({
    super.key,
    required this.controller,
    required this.currentLocale,
    required this.onLocaleChanged,
    required this.openManualLocation,
    required this.child,
    this.locationPromptFlow,
    this.languageSuggestionFlow,
  });

  final FirstRunController controller;
  final Locale currentLocale;

  /// Awaited language change: persistence and dependency updates must complete
  /// before the UI reports success.
  final LocaleChangeCallback onLocaleChanged;

  /// Opens the manual city picker and resolves to whether a city was set.
  final Future<bool> Function(BuildContext context) openManualLocation;

  final Widget child;

  /// Test seams. When omitted, the real sheet/dialog are used.
  final Future<LocationPromptChoice?> Function(BuildContext context)?
  locationPromptFlow;
  final Future<bool?> Function(
    BuildContext context,
    Locale target,
    String countryName,
  )?
  languageSuggestionFlow;

  @override
  State<FirstRunGate> createState() => _FirstRunGateState();
}

class _FirstRunGateState extends State<FirstRunGate> {
  // Guards against re-running or overlapping prompts on rebuild.
  bool _started = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _runFlow());
  }

  Future<void> _runFlow() async {
    if (_started) return;
    _started = true;
    if (!widget.controller.shouldOfferLocation()) return;
    if (!mounted) return;

    final choice = await _showLocationPrompt();
    // Any interaction (including dismissal) resolves the prompt so it does not
    // reappear on every launch.
    await widget.controller.markLocationPromptResolved();
    if (!mounted) return;

    switch (choice) {
      case LocationPromptChoice.detect:
        await _detectFlow();
      case LocationPromptChoice.manual:
        await _openManualThenSuggest();
      case LocationPromptChoice.later:
      case null:
        return;
    }
  }

  Future<LocationPromptChoice?> _showLocationPrompt() {
    final flow = widget.locationPromptFlow;
    if (flow != null) return flow(context);
    return showLocationPromptSheet(context);
  }

  Future<void> _detectFlow() async {
    if (_busy) return;
    _busy = true;
    try {
      final result = await widget.controller.detectLocation();
      if (!mounted) return;
      if (result.isSuccess) {
        await _maybeSuggestLanguage(result.countryCode);
        return;
      }
      final l10n = AppLocalizations.of(context)!;
      switch (result.status) {
        case LocationDetectionStatus.permanentlyDenied:
          await _handlePermanentDenial(l10n);
        case LocationDetectionStatus.servicesDisabled:
          await _handleServicesDisabled(l10n);
        case LocationDetectionStatus.permissionDenied:
        case LocationDetectionStatus.unavailable:
          _showManualFallbackSnack(l10n);
        case LocationDetectionStatus.success:
          break;
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _handlePermanentDenial(AppLocalizations l10n) async {
    final action = await showDialog<_PermanentDenialAction>(
      context: context,
      builder: (context) {
        return AlertDialog(
          content: Text(l10n.locationPermissionPermanentlyDeniedMessage),
          actions: [
            TextButton(
              onPressed:
                  () =>
                      Navigator.of(context).pop(_PermanentDenialAction.manual),
              child: Text(l10n.locationPromptManual),
            ),
            FilledButton(
              onPressed:
                  () => Navigator.of(
                    context,
                  ).pop(_PermanentDenialAction.openAppSettings),
              child: Text(l10n.prayerOpenSettings),
            ),
          ],
        );
      },
    );
    if (!mounted) return;
    switch (action) {
      case _PermanentDenialAction.manual:
        await _openManualThenSuggest();
      case _PermanentDenialAction.openAppSettings:
        // Open once; do not auto re-request permission on return.
        await widget.controller.openAppSettings();
      case null:
        break;
    }
  }

  Future<void> _handleServicesDisabled(AppLocalizations l10n) async {
    final action = await showDialog<_ServicesDisabledAction>(
      context: context,
      builder: (context) {
        return AlertDialog(
          content: Text(l10n.locationServicesDisabledMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed:
                  () =>
                      Navigator.of(context).pop(_ServicesDisabledAction.manual),
              child: Text(l10n.locationPromptManual),
            ),
            FilledButton(
              onPressed:
                  () => Navigator.of(
                    context,
                  ).pop(_ServicesDisabledAction.enableLocation),
              child: Text(l10n.locationServicesEnable),
            ),
          ],
        );
      },
    );
    if (!mounted) return;
    switch (action) {
      case _ServicesDisabledAction.enableLocation:
        // System location-services settings, not the app permission page.
        await widget.controller.openLocationServiceSettings();
      case _ServicesDisabledAction.manual:
        await _openManualThenSuggest();
      case null:
        break;
    }
  }

  void _showManualFallbackSnack(AppLocalizations l10n) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.locationPermissionDeniedMessage),
        action: SnackBarAction(
          label: l10n.locationPromptManual,
          onPressed: () => unawaited(_openManualThenSuggest()),
        ),
      ),
    );
  }

  /// Opens the manual city picker and, if a city was set, runs the usual
  /// country-based language suggestion.
  Future<void> _openManualThenSuggest() async {
    final citySet = await widget.openManualLocation(context);
    if (!mounted) return;
    if (!citySet) return;
    await _maybeSuggestLanguage(widget.controller.savedCountryCode);
  }

  Future<void> _maybeSuggestLanguage(String? countryCode) async {
    final suggestion = await widget.controller.languageSuggestion(
      countryCode: countryCode,
      currentLocale: widget.currentLocale,
    );
    if (suggestion == null) return;
    if (!mounted) return;

    final countryName = widget.controller.savedCountryName ?? '';
    final accepted = await _showLanguageSuggestion(suggestion, countryName);
    if (!mounted) return;

    if (accepted != true) {
      // Declining records the decision so the suggestion never reappears and
      // the language is never changed automatically.
      await widget.controller.declineLanguageSuggestion();
      return;
    }

    try {
      await widget.onLocaleChanged(suggestion, LocaleSelectionSource.country);
    } catch (_) {
      // Do not report a false success if persistence failed.
      return;
    }
    if (!mounted) return;
    final newL10n = lookupAppLocalizations(suggestion);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(newL10n.languageChangedMessage)));
  }

  Future<bool?> _showLanguageSuggestion(Locale target, String countryName) {
    final flow = widget.languageSuggestionFlow;
    if (flow != null) return flow(context, target, countryName);
    return showLanguageSuggestionDialog(
      context,
      targetLocale: target,
      countryName: countryName,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
