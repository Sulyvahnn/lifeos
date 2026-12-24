import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/updates/app_version.dart';

void main() {
  group('AppVersion parsing', () {
    test('parses supported GitHub release tag formats', () {
      expect(
        AppVersion.tryParseReleaseTag('v0.1.0-build.2'),
        const AppVersion(major: 0, minor: 1, patch: 0, buildNumber: 2),
      );
      expect(
        AppVersion.tryParseReleaseTag('1.2.3-build.14'),
        const AppVersion(major: 1, minor: 2, patch: 3, buildNumber: 14),
      );
      expect(
        AppVersion.tryParseReleaseTag('v0.2.0+7'),
        const AppVersion(major: 0, minor: 2, patch: 0, buildNumber: 7),
      );
      expect(
        AppVersion.tryParseReleaseTag('v0.2.0+build.9'),
        const AppVersion(major: 0, minor: 2, patch: 0, buildNumber: 9),
      );
      expect(
        AppVersion.tryParseReleaseTag('v0.1.0'),
        const AppVersion(major: 0, minor: 1, patch: 0),
      );
    });

    test('rejects malformed tags and formats display string cleanly', () {
      expect(AppVersion.tryParseReleaseTag('latest'), isNull);
      expect(AppVersion.tryParseReleaseTag('v0.1'), isNull);
      expect(
        const AppVersion(major: 0, minor: 1, patch: 0, buildNumber: 3)
            .toDisplayString(),
        'v0.1.0 (build 3)',
      );
      expect(
        const AppVersion(major: 0, minor: 1, patch: 0).toDisplayString(),
        'v0.1.0',
      );
    });

    test('constructs from installed versionName and buildNumber', () {
      final installed = AppVersion.fromInstalled(
        versionName: '0.1.0',
        buildNumber: 5,
      );
      expect(installed.toDisplayString(), 'v0.1.0 (build 5)');
      expect(
        () => AppVersion.fromInstalled(versionName: 'bad', buildNumber: 1),
        throwsFormatException,
      );
    });
  });

  group('AppVersion comparison', () {
    test('orders by semver components then buildNumber', () {
      const v010b1 = AppVersion(major: 0, minor: 1, patch: 0, buildNumber: 1);
      const v010b2 = AppVersion(major: 0, minor: 1, patch: 0, buildNumber: 2);
      const v011b1 = AppVersion(major: 0, minor: 1, patch: 1, buildNumber: 1);
      const v020b1 = AppVersion(major: 0, minor: 2, patch: 0, buildNumber: 1);
      const v100b1 = AppVersion(major: 1, minor: 0, patch: 0, buildNumber: 1);

      expect(v010b2 > v010b1, isTrue);
      expect(v011b1 > v010b2, isTrue);
      expect(v020b1 > v011b1, isTrue);
      expect(v100b1 > v020b1, isTrue);
      expect(v010b1 <= v010b1, isTrue);
      expect(v010b1 >= v010b2, isFalse);
    });
  });
}
