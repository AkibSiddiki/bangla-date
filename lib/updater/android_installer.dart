import 'package:flutter/services.dart';

class AndroidAppInfo {
  const AndroidAppInfo({
    required this.versionName,
    required this.versionCode,
    required this.supportedAbis,
    required this.updatesDir,
  });

  final String versionName;
  final int versionCode;
  final List<String> supportedAbis;
  final String updatesDir;
}

/// Bridge to Android native package info, install permission, and FileProvider installer.
class AndroidInstaller {
  static const MethodChannel _channel = MethodChannel('com.bangladate.app/updater');

  Future<AndroidAppInfo> getAppInfo() async {
    final map = await _channel.invokeMapMethod<String, dynamic>('getAppInfo');
    if (map == null) {
      throw PlatformException(
        code: 'APP_INFO_NULL',
        message: 'Native getAppInfo returned null.',
      );
    }
    return AndroidAppInfo(
      versionName: (map['versionName'] as String?) ?? '1.0.0',
      versionCode: (map['versionCode'] as int?) ?? 1,
      supportedAbis: ((map['supportedAbis'] as List<dynamic>?) ?? const <dynamic>[])
          .map((e) => e.toString())
          .toList(),
      updatesDir: (map['updatesDir'] as String?) ?? '',
    );
  }

  Future<bool> canRequestPackageInstalls() async {
    final result = await _channel.invokeMethod<bool>('canRequestPackageInstalls');
    return result ?? false;
  }

  Future<void> openInstallPermissionSettings() async {
    await _channel.invokeMethod<void>('openInstallPermissionSettings');
  }

  Future<bool> installApk(String path) async {
    final result = await _channel.invokeMethod<bool>(
      'installApk',
      <String, dynamic>{'path': path},
    );
    return result ?? false;
  }
}
