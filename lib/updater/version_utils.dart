/// Represents a parsed semantic version (major.minor.patch).
class SemanticVersion implements Comparable<SemanticVersion> {
  const SemanticVersion(this.major, this.minor, this.patch);

  final int major;
  final int minor;
  final int patch;

  /// Parses version strings such as "v1.2.3", "1.2.3", "v1.2", or "1.2.3+4".
  /// Returns `null` if the string does not contain a valid numeric version.
  static SemanticVersion? tryParse(String raw) {
    var cleaned = raw.trim();
    if (cleaned.startsWith('v') || cleaned.startsWith('V')) {
      cleaned = cleaned.substring(1);
    }
    // Strip build metadata (+...) and pre-release (-...) for base comparison.
    final plusIndex = cleaned.indexOf('+');
    if (plusIndex != -1) {
      cleaned = cleaned.substring(0, plusIndex);
    }
    final dashIndex = cleaned.indexOf('-');
    if (dashIndex != -1) {
      cleaned = cleaned.substring(0, dashIndex);
    }

    final parts = cleaned.split('.');
    if (parts.isEmpty || parts.length > 3) {
      return null;
    }

    final numbers = <int>[];
    for (final part in parts) {
      final value = int.tryParse(part);
      if (value == null || value < 0) {
        return null;
      }
      numbers.add(value);
    }

    return SemanticVersion(
      numbers[0],
      numbers.length > 1 ? numbers[1] : 0,
      numbers.length > 2 ? numbers[2] : 0,
    );
  }

  @override
  int compareTo(SemanticVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    return patch.compareTo(other.patch);
  }

  @override
  bool operator ==(Object other) =>
      other is SemanticVersion &&
      major == other.major &&
      minor == other.minor &&
      patch == other.patch;

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => '$major.$minor.$patch';
}

/// Returns true when [remoteTag] represents a strictly newer version than [installedVersion].
bool isRemoteNewer(String installedVersion, String remoteTag) {
  final installed = SemanticVersion.tryParse(installedVersion);
  final remote = SemanticVersion.tryParse(remoteTag);
  if (installed == null || remote == null) {
    return false;
  }
  return remote.compareTo(installed) > 0;
}

/// Minimal metadata for a GitHub release asset.
class GitHubApkAsset {
  const GitHubApkAsset({
    required this.name,
    required this.downloadUrl,
    required this.size,
  });

  final String name;
  final String downloadUrl;
  final int size;
}

const List<String> _knownAbiTokens = <String>[
  'arm64-v8a',
  'armeabi-v7a',
  'x86_64',
  'x86',
];

/// Selects the best `.apk` asset from [assets] for [supportedAbis].
///
/// Prefers a universal APK (or one without an ABI token), then the highest-priority
/// matching ABI in [supportedAbis], and otherwise falls back to the first `.apk`.
GitHubApkAsset? selectApkAsset(
  List<GitHubApkAsset> assets,
  List<String> supportedAbis,
) {
  final apkAssets = assets
      .where((a) => a.name.toLowerCase().endsWith('.apk'))
      .toList();
  if (apkAssets.isEmpty) {
    return null;
  }
  if (apkAssets.length == 1) {
    return apkAssets.first;
  }

  for (final asset in apkAssets) {
    final lower = asset.name.toLowerCase();
    if (lower.contains('universal')) {
      return asset;
    }
  }

  for (final abi in supportedAbis) {
    final lowerAbi = abi.toLowerCase();
    for (final asset in apkAssets) {
      if (asset.name.toLowerCase().contains(lowerAbi)) {
        return asset;
      }
    }
  }

  for (final asset in apkAssets) {
    final lower = asset.name.toLowerCase();
    final hasAbiToken = _knownAbiTokens.any(lower.contains);
    if (!hasAbiToken) {
      return asset;
    }
  }

  return apkAssets.first;
}
