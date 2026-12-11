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
      if (response.statusCode == HttpStatus.ok) {
        final body =
            await response.transform(utf8.decoder).join().timeout(_apiTimeout);
        return _parseApiRelease(body, installedVersion, supportedAbis);
      }

      // Fall back to github.com web redirect when api.github.com is rate-limited
      // (403/429) or returns another non-OK status.
      return await _checkViaWebRedirect(
        client: client,
        repo: trimmedRepo,
        installedVersion: installedVersion,
        supportedAbis: supportedAbis,
      );
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  GitHubReleaseInfo? _parseApiRelease(
    String body,
    String installedVersion,
    List<String> supportedAbis,
  ) {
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
  }

  Future<GitHubReleaseInfo?> _checkViaWebRedirect({
    required HttpClient client,
    required String repo,
    required String installedVersion,
    required List<String> supportedAbis,
  }) async {
    final latestUri = Uri.https('github.com', '/$repo/releases/latest');
    final request = await client.getUrl(latestUri).timeout(_apiTimeout);
    request.followRedirects = false;
    request.headers.set(HttpHeaders.userAgentHeader, 'BanglaDate-Android-Updater');

    final response = await request.close().timeout(_apiTimeout);
    await response.drain<void>();

    final location = response.headers.value(HttpHeaders.locationHeader);
    if (location == null) {
      return null;
    }

    final tagName = extractTagFromReleaseLocation(location);
    if (tagName == null || !isRemoteNewer(installedVersion, tagName)) {
      return null;
    }

    final assetsUri = Uri.https(
      'github.com',
      '/$repo/releases/expanded_assets/$tagName',
    );
    final assetsReq = await client.getUrl(assetsUri).timeout(_apiTimeout);
    assetsReq.headers.set(HttpHeaders.userAgentHeader, 'BanglaDate-Android-Updater');

    final assetsResp = await assetsReq.close().timeout(_apiTimeout);
    if (assetsResp.statusCode != HttpStatus.ok) {
      return null;
    }

    final html =
        await assetsResp.transform(utf8.decoder).join().timeout(_apiTimeout);
    final assets = parseExpandedAssetsHtml(html);
    final selected = selectApkAsset(assets, supportedAbis);
    if (selected == null) {
      return null;
    }

    return GitHubReleaseInfo(tagName: tagName, asset: selected);
  }

  /// Extracts the release tag from a GitHub `/releases/tag/<tag>` redirect URL.
  static String? extractTagFromReleaseLocation(String location) {
    final uri = Uri.tryParse(location);
    if (uri == null) return null;
    final segments = uri.pathSegments;
    final tagIndex = segments.indexOf('tag');
    if (tagIndex == -1 || tagIndex + 1 >= segments.length) {
      return null;
    }
    final tag = Uri.decodeComponent(segments[tagIndex + 1]).trim();
    return tag.isEmpty ? null : tag;
  }

  /// Parses `.apk` download links from GitHub's `expanded_assets` HTML fragment.
  static List<GitHubApkAsset> parseExpandedAssetsHtml(String html) {
    final regex = RegExp(r'href="([^"]+\.apk)"', caseSensitive: false);
    final assets = <GitHubApkAsset>[];
    final seenUrls = <String>{};

    for (final match in regex.allMatches(html)) {
      final href = match.group(1);
      if (href == null || href.isEmpty) continue;

      final resolved = href.startsWith('http')
          ? href
          : 'https://github.com${href.startsWith('/') ? '' : '/'}$href';
      if (!seenUrls.add(resolved)) continue;

      final uri = Uri.tryParse(resolved);
      if (uri == null || uri.pathSegments.isEmpty) continue;
      final name = Uri.decodeComponent(uri.pathSegments.last);
      assets.add(GitHubApkAsset(name: name, downloadUrl: resolved, size: 0));
    }

    return assets;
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
