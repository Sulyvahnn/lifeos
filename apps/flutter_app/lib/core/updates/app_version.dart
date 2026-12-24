import 'package:meta/meta.dart';

/// Semantic app version plus monotonic build number used to compare installed
/// Android APKs against GitHub Release tags (e.g. `v0.1.0-build.2`).
@immutable
class AppVersion implements Comparable<AppVersion> {
  const AppVersion({
    required this.major,
    required this.minor,
    required this.patch,
    this.buildNumber = 0,
  });

  /// Constructs an [AppVersion] from Android `PackageInfo` values.
  factory AppVersion.fromInstalled({
    required String versionName,
    required int buildNumber,
  }) {
    final parsed = tryParseReleaseTag(versionName);
    if (parsed == null) {
      throw FormatException(
        'Invalid installed version name.',
        versionName,
      );
    }
    return AppVersion(
      major: parsed.major,
      minor: parsed.minor,
      patch: parsed.patch,
      buildNumber: buildNumber,
    );
  }

  static final RegExp _tagPattern = RegExp(
    r'^v?(\d+)\.(\d+)\.(\d+)(?:(?:-build\.|\+build\.|\+)(\d+))?$',
  );

  final int major;
  final int minor;
  final int patch;
  final int buildNumber;

  /// Parses release tags such as `v0.1.0-build.2`, `0.1.0-build.2`, `v0.1.0+2`,
  /// `v0.1.0+build.2`, or `v0.1.0`. Returns `null` when malformed.
  static AppVersion? tryParseReleaseTag(String tag) {
    final trimmed = tag.trim();
    final match = _tagPattern.firstMatch(trimmed);
    if (match == null) {
      return null;
    }
    final major = int.parse(match.group(1)!);
    final minor = int.parse(match.group(2)!);
    final patch = int.parse(match.group(3)!);
    final buildRaw = match.group(4);
    final buildNumber = buildRaw == null ? 0 : int.parse(buildRaw);
    return AppVersion(
      major: major,
      minor: minor,
      patch: patch,
      buildNumber: buildNumber,
    );
  }

  String toDisplayString() {
    if (buildNumber > 0) {
      return 'v$major.$minor.$patch (build $buildNumber)';
    }
    return 'v$major.$minor.$patch';
  }

  @override
  int compareTo(AppVersion other) {
    if (major != other.major) {
      return major.compareTo(other.major);
    }
    if (minor != other.minor) {
      return minor.compareTo(other.minor);
    }
    if (patch != other.patch) {
      return patch.compareTo(other.patch);
    }
    return buildNumber.compareTo(other.buildNumber);
  }

  bool operator <(AppVersion other) => compareTo(other) < 0;
  bool operator <=(AppVersion other) => compareTo(other) <= 0;
  bool operator >(AppVersion other) => compareTo(other) > 0;
  bool operator >=(AppVersion other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AppVersion &&
            other.major == major &&
            other.minor == minor &&
            other.patch == patch &&
            other.buildNumber == buildNumber;
  }

  @override
  int get hashCode => Object.hash(major, minor, patch, buildNumber);

  @override
  String toString() => toDisplayString();
}
