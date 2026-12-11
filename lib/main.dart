import 'dart:async';

import 'package:bangla_date/calendar/bangla_date.dart';
import 'package:bangla_date/config/app_config.dart';
import 'package:bangla_date/updater/android_installer.dart';
import 'package:bangla_date/updater/force_update_dialog.dart';
import 'package:bangla_date/updater/github_updater.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const BanglaDateApp());
}

class BanglaDateApp extends StatelessWidget {
  const BanglaDateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bangla Date',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: const ColorScheme.light(
          surface: Color(0xFFFAFAFA),
          onSurface: Color(0xFF111111),
          primary: Color(0xFF111111),
          onPrimary: Color(0xFFFAFAFA),
          error: Color(0xFFB00020),
        ),
        scaffoldBackgroundColor: const Color(0xFFFAFAFA),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          surface: Color(0xFF0E0E0E),
          onSurface: Color(0xFFF3F3F3),
          primary: Color(0xFFF3F3F3),
          onPrimary: Color(0xFF0E0E0E),
          error: Color(0xFFCF6679),
        ),
        scaffoldBackgroundColor: const Color(0xFF0E0E0E),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final AndroidInstaller _installer = AndroidInstaller();
  final GitHubUpdater _updater = GitHubUpdater();

  DateTime _now = DateTime.now();
  String _appVersion = '1.0.0';
  Timer? _midnightTimer;
  bool _updateDialogShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnightRefresh();
    _initAppAndCheckUpdates();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _midnightTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshDateIfChanged();
    }
  }

  void _refreshDateIfChanged() {
    final current = DateTime.now();
    if (current.year != _now.year ||
        current.month != _now.month ||
        current.day != _now.day) {
      setState(() {
        _now = current;
      });
    }
    _scheduleMidnightRefresh();
  }

  void _scheduleMidnightRefresh() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    final delay = nextMidnight.difference(now) + const Duration(milliseconds: 50);
    _midnightTimer = Timer(delay, () {
      if (!mounted) return;
      _refreshDateIfChanged();
    });
  }

  Future<void> _initAppAndCheckUpdates() async {
    try {
      final info = await _installer.getAppInfo();
      if (!mounted) return;

      setState(() {
        _appVersion = info.versionName;
      });

      // Clean up any leftover APK downloads from previous sessions.
      await _updater.cleanupOldApks(info.updatesDir);

      final release = await _updater.checkForUpdate(
        repo: githubRepo,
        installedVersion: info.versionName,
        supportedAbis: info.supportedAbis,
      );

      if (!mounted || release == null || _updateDialogShown) {
        return;
      }

      _updateDialogShown = true;
      await ForceUpdateDialog.show(
        context: context,
        release: release,
        updatesDir: info.updatesDir,
        updater: _updater,
        installer: _installer,
      );
    } catch (_) {
      // Fail open on startup errors so the calendar remains usable.
    }
  }

  @override
  Widget build(BuildContext context) {
    final banglaDate = BanglaDate.fromGregorian(_now);
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              const Spacer(),
              Center(
                child: Text(
                  banglaDate.formatted,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                    letterSpacing: -0.2,
                    color: onSurface,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'v$_appVersion',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0.4,
                  color: onSurface.withValues(alpha: 0.45),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
