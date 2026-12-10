/// Local policy for soft vs forced updates.
///
/// Remote config can later override [forceBelowVersion] without changing UI code.
abstract final class AppUpdatePolicy {
  static const androidPackageId = 'com.taqwaacademy.app';
  static const iosBundleId = 'com.taqwaacademy.app';

  /// Soft reminder cooldown after the user taps "Later".
  static const softPromptCooldown = Duration(hours: 24);

  /// Delay after first frame so onboarding prompts can appear first.
  static const startupDelay = Duration(seconds: 2);

  /// If the installed [versionName] is strictly below this value, require update.
  /// Example: `'100.7.0'`. Keep `null` for soft-only behaviour.
  static const String? forceBelowVersion = null;

  static bool shouldForce(String installedVersionName) {
    final floor = forceBelowVersion;
    if (floor == null || floor.isEmpty) return false;
    return compareVersions(installedVersionName, floor) < 0;
  }

  /// Returns negative if [a] < [b], 0 if equal, positive if [a] > [b].
  static int compareVersions(String a, String b) {
    final pa = _parts(a);
    final pb = _parts(b);
    final n = pa.length > pb.length ? pa.length : pb.length;
    for (var i = 0; i < n; i++) {
      final av = i < pa.length ? pa[i] : 0;
      final bv = i < pb.length ? pb[i] : 0;
      if (av != bv) return av.compareTo(bv);
    }
    return 0;
  }

  static bool isRemoteNewer(String remote, String installed) =>
      compareVersions(remote, installed) > 0;

  static List<int> _parts(String version) {
    final core = version.split(RegExp(r'[-+]')).first;
    return core
        .split('.')
        .map((p) => int.tryParse(p.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
  }
}
