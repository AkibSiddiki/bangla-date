import 'dart:io';

import 'package:bangla_date/updater/android_installer.dart';
import 'package:bangla_date/updater/github_updater.dart';
import 'package:flutter/material.dart';

enum _UpdateStage {
  idle,
  downloading,
  awaitingPermission,
  readyToInstall,
  error,
}

/// Modal dialog that offers an optional app update.
class ForceUpdateDialog extends StatefulWidget {
  const ForceUpdateDialog({
    super.key,
    required this.release,
    required this.updatesDir,
    required this.updater,
    required this.installer,
  });

  final GitHubReleaseInfo release;
  final String updatesDir;
  final GitHubUpdater updater;
  final AndroidInstaller installer;

  static Future<void> show({
    required BuildContext context,
    required GitHubReleaseInfo release,
    required String updatesDir,
    required GitHubUpdater updater,
    required AndroidInstaller installer,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => ForceUpdateDialog(
        release: release,
        updatesDir: updatesDir,
        updater: updater,
        installer: installer,
      ),
    );
  }

  @override
  State<ForceUpdateDialog> createState() => _ForceUpdateDialogState();
}

class _ForceUpdateDialogState extends State<ForceUpdateDialog>
    with WidgetsBindingObserver {
  _UpdateStage _stage = _UpdateStage.idle;
  int _receivedBytes = 0;
  int _totalBytes = 0;
  String? _cachedApkPath;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _stage == _UpdateStage.awaitingPermission) {
      _checkPermissionAndInstall();
    }
  }

  Future<void> _onUpdatePressed() async {
    final existingPath = _cachedApkPath;
    if (existingPath != null && await File(existingPath).exists()) {
      await _checkPermissionAndInstall();
      return;
    }

    setState(() {
      _stage = _UpdateStage.downloading;
      _receivedBytes = 0;
      _totalBytes = widget.release.asset.size;
      _errorMessage = null;
    });

    final sanitizedTag = widget.release.tagName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final targetPath = '${widget.updatesDir}/bangla-date-$sanitizedTag.apk';

    try {
      final downloaded = await widget.updater.downloadApk(
        url: widget.release.asset.downloadUrl,
        destinationPath: targetPath,
        onProgress: (received, total) {
          if (!mounted) return;
          setState(() {
            _receivedBytes = received;
            if (total > 0) {
              _totalBytes = total;
            }
          });
        },
      );
      _cachedApkPath = downloaded.path;
      await _checkPermissionAndInstall();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _stage = _UpdateStage.error;
        _errorMessage = 'Download failed. Please check your connection and try again.';
      });
    }
  }

  Future<void> _checkPermissionAndInstall() async {
    final apkPath = _cachedApkPath;
    if (apkPath == null) return;

    try {
      final canInstall = await widget.installer.canRequestPackageInstalls();
      if (!mounted) return;

      if (!canInstall) {
        setState(() {
          _stage = _UpdateStage.awaitingPermission;
        });
        return;
      }

      setState(() {
        _stage = _UpdateStage.readyToInstall;
      });
      await widget.installer.installApk(apkPath);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _stage = _UpdateStage.error;
        _errorMessage = 'Unable to launch the installer. Please try again.';
      });
    }
  }

  Future<void> _openSettings() async {
    await widget.installer.openInstallPermissionSettings();
  }

  String _formatProgressLabel() {
    if (_totalBytes <= 0) {
      final mb = (_receivedBytes / (1024 * 1024)).toStringAsFixed(1);
      return 'Downloading... $mb MB';
    }
    final percent = ((_receivedBytes / _totalBytes) * 100).clamp(0, 100).round();
    final receivedMb = (_receivedBytes / (1024 * 1024)).toStringAsFixed(1);
    final totalMb = (_totalBytes / (1024 * 1024)).toStringAsFixed(1);
    return '$percent% ($receivedMb / $totalMb MB)';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final displayTag = widget.release.tagName.startsWith('v')
        ? widget.release.tagName
        : 'v${widget.release.tagName}';

    final isDownloading = _stage == _UpdateStage.downloading;

    return PopScope(
      canPop: !isDownloading,
      child: AlertDialog(
        title: const Text('Update Available'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'A new version ($displayTag) is available. Would you like to update now?',
            ),
            if (_stage == _UpdateStage.downloading) ...[
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: _totalBytes > 0
                    ? (_receivedBytes / _totalBytes).clamp(0.0, 1.0)
                    : null,
              ),
              const SizedBox(height: 8),
              Text(
                _formatProgressLabel(),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ] else if (_stage == _UpdateStage.awaitingPermission) ...[
              const SizedBox(height: 16),
              Text(
                'Please allow "Install unknown apps" for Bangla Date in Settings, then return here to finish updating.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ] else if (_stage == _UpdateStage.readyToInstall) ...[
              const SizedBox(height: 16),
              Text(
                'Update downloaded. Tap Install Update to continue.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ] else if (_stage == _UpdateStage.error && _errorMessage != null) ...[
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: colorScheme.error),
              ),
            ],
          ],
        ),
        actions: [
          if (!isDownloading)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Later'),
            ),
          if (_stage == _UpdateStage.idle)
            FilledButton(
              onPressed: _onUpdatePressed,
              child: const Text('Update'),
            )
          else if (_stage == _UpdateStage.awaitingPermission)
            FilledButton(
              onPressed: _openSettings,
              child: const Text('Open Settings'),
            )
          else if (_stage == _UpdateStage.readyToInstall)
            FilledButton(
              onPressed: _checkPermissionAndInstall,
              child: const Text('Install Update'),
            )
          else if (_stage == _UpdateStage.error)
            FilledButton(
              onPressed: _onUpdatePressed,
              child: const Text('Retry'),
            ),
        ],
      ),
    );
  }
}
