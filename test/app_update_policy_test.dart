import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/app_update/domain/app_update_policy.dart';

void main() {
  group('AppUpdatePolicy.compareVersions', () {
    test('orders semantic versions', () {
      expect(
        AppUpdatePolicy.compareVersions('100.6.0', '100.7.0'),
        lessThan(0),
      );
      expect(AppUpdatePolicy.compareVersions('100.7.0', '100.7.0'), 0);
      expect(
        AppUpdatePolicy.compareVersions('100.8.0', '100.7.0'),
        greaterThan(0),
      );
    });

    test('handles unequal part lengths', () {
      expect(AppUpdatePolicy.compareVersions('1.2', '1.2.0'), 0);
      expect(AppUpdatePolicy.compareVersions('1.2.1', '1.2'), greaterThan(0));
    });

    test('isRemoteNewer', () {
      expect(AppUpdatePolicy.isRemoteNewer('100.8.0', '100.7.0'), isTrue);
      expect(AppUpdatePolicy.isRemoteNewer('100.7.0', '100.7.0'), isFalse);
      expect(AppUpdatePolicy.isRemoteNewer('100.6.0', '100.7.0'), isFalse);
    });

    test('shouldForce is off when floor is null', () {
      expect(AppUpdatePolicy.shouldForce('1.0.0'), isFalse);
    });
  });
}
