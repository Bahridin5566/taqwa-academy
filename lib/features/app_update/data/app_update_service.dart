import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:taqwa_academy/features/app_update/domain/app_update_check_result.dart';
import 'package:taqwa_academy/features/app_update/domain/app_update_policy.dart';
import 'package:url_launcher/url_launcher.dart';

/// Hybrid A+D update checker:
/// - Android: Google Play In-App Updates
/// - iOS: App Store lookup + open store listing
class AppUpdateService {
  AppUpdateService({http.Client? httpClient})
    : _http = httpClient ?? http.Client();

  final http.Client _http;

  Future<AppUpdateCheckResult> checkForUpdate() async {
    if (kIsWeb) return const AppUpdateCheckResult.none();

    final packageInfo = await PackageInfo.fromPlatform();
    final installed = packageInfo.version;
    final force = AppUpdatePolicy.shouldForce(installed);

    if (Platform.isAndroid) {
      return _checkAndroid(force: force);
    }
    if (Platform.isIOS) {
      return _checkIos(installedVersion: installed, force: force);
    }
    return const AppUpdateCheckResult.none();
  }

  Future<AppUpdateCheckResult> _checkAndroid({required bool force}) async {
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability != UpdateAvailability.updateAvailable) {
        return const AppUpdateCheckResult.none();
      }
      return AppUpdateCheckResult(
        kind: force ? AppUpdateKind.force : AppUpdateKind.soft,
        usePlayInAppUpdate: true,
        storeUri: Uri.parse(
          'https://play.google.com/store/apps/details?id=${AppUpdatePolicy.androidPackageId}',
        ),
      );
    } catch (_) {
      // Sideloaded APK / emulator without Play Services: stay silent.
      return const AppUpdateCheckResult.none();
    }
  }

  Future<AppUpdateCheckResult> _checkIos({
    required String installedVersion,
    required bool force,
  }) async {
    try {
      final uri = Uri.https('itunes.apple.com', '/lookup', {
        'bundleId': AppUpdatePolicy.iosBundleId,
      });
      final response = await _http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) {
        return const AppUpdateCheckResult.none();
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final results = body['results'] as List<dynamic>? ?? const [];
      if (results.isEmpty) {
        return const AppUpdateCheckResult.none();
      }
      final first = results.first as Map<String, dynamic>;
      final remoteVersion = first['version'] as String?;
      final trackId = first['trackId'];
      if (remoteVersion == null ||
          !AppUpdatePolicy.isRemoteNewer(remoteVersion, installedVersion)) {
        return const AppUpdateCheckResult.none();
      }
      final storeUri =
          trackId == null
              ? null
              : Uri.parse('https://apps.apple.com/app/id$trackId');
      return AppUpdateCheckResult(
        kind: force ? AppUpdateKind.force : AppUpdateKind.soft,
        storeVersion: remoteVersion,
        storeUri: storeUri,
      );
    } catch (_) {
      return const AppUpdateCheckResult.none();
    }
  }

  /// Starts the Play flexible or immediate update flow.
  Future<bool> startAndroidUpdate({required bool force}) async {
    if (!Platform.isAndroid) return false;
    try {
      if (force) {
        final result = await InAppUpdate.performImmediateUpdate();
        return result == AppUpdateResult.success;
      }
      final result = await InAppUpdate.startFlexibleUpdate();
      if (result == AppUpdateResult.success) {
        await InAppUpdate.completeFlexibleUpdate();
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> openStoreListing(Uri? uri) async {
    if (uri == null) return false;
    if (await canLaunchUrl(uri)) {
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return false;
  }
}
