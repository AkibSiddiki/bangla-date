import 'dart:convert';
import 'dart:io';

import 'package:bangla_date/updater/version_utils.dart';

class GitHubReleaseInfo {
  const GitHubReleaseInfo({
    required this.tagName,
    required this.asset,
  });

  final String tagName;
  final GitHubApkAsset asset;
}

class GitHubUpdater {
  static const Duration _apiTimeout = Duration(seconds: 10);
  static const Duration _downloadTimeout = Duration(minutes: 3);

  /// Checks GitHub Releases for a newer version.
  ///
  /// Fails open (returns `null`) when [repo] is unconfigured, the device is
  /// offline, GitHub rate-limits the request, or no newer APK release exists.
  Future<GitHubReleaseInfo?> checkForUpdate({
    required String repo,
    required String installedVersion,
    required List<String> supportedAbis,
  }) async {
    final trimmedRepo = repo.trim();
    if (trimmedRepo.isEmpty ||
        trimmedRepo == 'OWNER/REPO' ||
        !trimmedRepo.contains('/')) {
      return null;
    }

    final client = HttpClient()..connectionTimeout = _apiTimeout;
    try {
      final uri = Uri.https(
        'api.github.com',
        '/repos/$trimmedRepo/releases/latest',
      );
      final request = await client.getUrl(uri).timeout(_apiTimeout);
      request.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
      request.headers.set(HttpHeaders.userAgentHeader, 'BanglaDate-Android-Updater');

      final response = await request.close().timeout(_apiTimeout);
      if (response.statusCode != HttpStatus.ok) {
        return null;
      }

      final body = await response.transform(utf8.decoder).join().timeout(_apiTimeout);
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }

      final tagName = decoded['tag_name'] as String?;
      if (tagName == null || !isRemoteNewer(installedVersion, tagName)) {
        return null;
      }

      final rawAssets = decoded['assets'];
      if (rawAssets is! List<dynamic>) {
        return null;
      }

      final assets = <GitHubApkAsset>[];
      for (final item in rawAssets) {
        if (item is Map<String, dynamic>) {
          final name = item['name'] as String?;
          final url = item['browser_download_url'] as String?;
          final size = (item['size'] as num?)?.toInt() ?? 0;
          if (name != null && url != null) {
            assets.add(GitHubApkAsset(name: name, downloadUrl: url, size: size));
          }
        }
      }

      final selected = selectApkAsset(assets, supportedAbis);
      if (selected == null) {
        return null;
      }

      return GitHubReleaseInfo(tagName: tagName, asset: selected);
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  /// Downloads an APK from [url] to [destinationPath], reporting progress.
  Future<File> downloadApk({
    required String url,
    required String destinationPath,
    required void Function(int receivedBytes, int totalBytes) onProgress,
  }) async {
    final destFile = File(destinationPath);
    await destFile.parent.create(recursive: true);

    final partFile = File('$destinationPath.part');
    if (await partFile.exists()) {
      await partFile.delete();
    }

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    IOSink? sink;
    try {
      final uri = Uri.parse(url);
      final request = await client.getUrl(uri).timeout(_downloadTimeout);
      request.headers.set(HttpHeaders.userAgentHeader, 'BanglaDate-Android-Updater');

      final response = await request.close().timeout(_downloadTimeout);
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException(
          'Download failed with HTTP ${response.statusCode}',
          uri: uri,
        );
      }

      final totalBytes = response.contentLength;
      var receivedBytes = 0;
      sink = partFile.openWrite();

      await for (final chunk in response.timeout(_downloadTimeout)) {
        sink.add(chunk);
        receivedBytes += chunk.length;
        onProgress(receivedBytes, totalBytes);
      }

      await sink.flush();
      await sink.close();
      sink = null;

      if (await destFile.exists()) {
        await destFile.delete();
      }
      return await partFile.rename(destinationPath);
    } catch (e) {
      await sink?.close();
      if (await partFile.exists()) {
        await partFile.delete();
      }
      rethrow;
    } finally {
      client.close(force: true);
    }
  }

  /// Removes stale `.apk` and `.part` files from [updatesDir].
  Future<void> cleanupOldApks(String updatesDir) async {
    if (updatesDir.isEmpty) return;
    final dir = Directory(updatesDir);
    if (!await dir.exists()) return;
    await for (final entity in dir.list()) {
      if (entity is File &&
          (entity.path.endsWith('.apk') || entity.path.endsWith('.part'))) {
        try {
          await entity.delete();
        } catch (_) {
          // Ignore best-effort cleanup errors.
        }
      }
    }
  }
}
