import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/features/app_update/data/app_update_prefs.dart';
import 'package:taqwa_academy/features/app_update/data/app_update_service.dart';
import 'package:taqwa_academy/features/app_update/domain/app_update_check_result.dart';
import 'package:taqwa_academy/features/app_update/domain/app_update_policy.dart';
import 'package:taqwa_academy/features/app_update/presentation/app_update_dialog.dart';

/// Non-blocking host: checks for store updates after startup and shows a calm prompt.
class AppUpdateHost extends StatefulWidget {
  const AppUpdateHost({
    super.key,
    required this.child,
    this.service,
    this.enabled = true,
  });

  final Widget child;
  final AppUpdateService? service;
  final bool enabled;

  @override
  State<AppUpdateHost> createState() => _AppUpdateHostState();
}

class _AppUpdateHostState extends State<AppUpdateHost> {
  bool _started = false;

  @override
  void initState() {
    super.initState();
    if (!widget.enabled || kIsWeb) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_runAfterDelay());
    });
  }

  Future<void> _runAfterDelay() async {
    await Future<void>.delayed(AppUpdatePolicy.startupDelay);
    if (!mounted || _started) return;
    _started = true;
    await _checkAndPrompt();
  }

  Future<void> _checkAndPrompt() async {
    try {
      final prefs = AppUpdatePrefs(await SharedPreferences.getInstance());
      final service = widget.service ?? AppUpdateService();
      final result = await service.checkForUpdate();
      if (!mounted || !result.isAvailable) return;

      if (result.kind == AppUpdateKind.soft && prefs.isSoftSnoozed) {
        return;
      }

      final shouldUpdate = await showAppUpdateDialog(context, result: result);
      if (!mounted) return;

      if (shouldUpdate != true) {
        if (result.kind == AppUpdateKind.soft) {
          await prefs.snoozeSoftPrompt();
        }
        return;
      }

      if (result.usePlayInAppUpdate) {
        final ok = await service.startAndroidUpdate(
          force: result.kind == AppUpdateKind.force,
        );
        if (!ok && result.storeUri != null) {
          await service.openStoreListing(result.storeUri);
        }
        return;
      }

      await service.openStoreListing(result.storeUri);
    } catch (_) {
      // Never block the app on update-check failures.
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
