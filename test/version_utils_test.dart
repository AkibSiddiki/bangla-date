import 'package:bangla_date/updater/version_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isRemoteNewer', () {
    test('detects newer semantic versions with or without v prefix', () {
      expect(isRemoteNewer('1.0.0', 'v1.0.1'), isTrue);
      expect(isRemoteNewer('v1.0.0', '1.1.0'), isTrue);
      expect(isRemoteNewer('1.0.0', 'v2.0'), isTrue);
      expect(isRemoteNewer('1.0.0', '1.0.0+2'), isFalse);
      expect(isRemoteNewer('1.2.0', 'v1.1.9'), isFalse);
      expect(isRemoteNewer('1.0.0', 'invalid-tag'), isFalse);
    });
  });

  group('selectApkAsset', () {
    test('prefers universal APK when multiple APKs exist', () {
      final assets = [
        const GitHubApkAsset(
          name: 'app-arm64-v8a-release.apk',
          downloadUrl: 'https://example.com/arm64.apk',
          size: 100,
        ),
        const GitHubApkAsset(
          name: 'app-universal-release.apk',
          downloadUrl: 'https://example.com/universal.apk',
          size: 120,
        ),
      ];
      final selected = selectApkAsset(assets, ['arm64-v8a', 'armeabi-v7a']);
      expect(selected?.name, 'app-universal-release.apk');
    });

    test('matches device ABI priority when no universal APK exists', () {
      final assets = [
        const GitHubApkAsset(
          name: 'notes.txt',
          downloadUrl: 'https://example.com/notes.txt',
          size: 10,
        ),
        const GitHubApkAsset(
          name: 'app-armeabi-v7a-release.apk',
          downloadUrl: 'https://example.com/v7a.apk',
          size: 100,
        ),
        const GitHubApkAsset(
          name: 'app-arm64-v8a-release.apk',
          downloadUrl: 'https://example.com/arm64.apk',
          size: 110,
        ),
      ];
      final selected = selectApkAsset(assets, ['arm64-v8a', 'armeabi-v7a']);
      expect(selected?.name, 'app-arm64-v8a-release.apk');
    });

    test('returns null when no .apk assets are present', () {
      final assets = [
        const GitHubApkAsset(
          name: 'checksums.sha256',
          downloadUrl: 'https://example.com/checksums.sha256',
          size: 10,
        ),
      ];
      expect(selectApkAsset(assets, ['arm64-v8a']), isNull);
    });
  });
}
