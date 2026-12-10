enum AppUpdateKind { none, soft, force }

/// Result of a store / Play Core availability check.
class AppUpdateCheckResult {
  const AppUpdateCheckResult({
    required this.kind,
    this.storeVersion,
    this.storeUri,
    this.usePlayInAppUpdate = false,
  });

  const AppUpdateCheckResult.none()
    : kind = AppUpdateKind.none,
      storeVersion = null,
      storeUri = null,
      usePlayInAppUpdate = false;

  final AppUpdateKind kind;
  final String? storeVersion;
  final Uri? storeUri;

  /// Android Play Core flexible / immediate update path.
  final bool usePlayInAppUpdate;

  bool get isAvailable => kind != AppUpdateKind.none;
}
