import 'dart:async';

import 'package:bangla_date/config/app_config.dart';
import 'package:bangla_date/screens/bangladesh_guide_screen.dart';
import 'package:bangla_date/screens/calendar_screen.dart';
import 'package:bangla_date/screens/today_screen.dart';
import 'package:bangla_date/theme/warm_theme.dart';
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
      title: 'বাংলা বর্ষপঞ্জি',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: WarmTheme.light,
      darkTheme: WarmTheme.dark,
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  final AndroidInstaller _installer = AndroidInstaller();
  final GitHubUpdater _updater = GitHubUpdater();

  int _currentIndex = 0;
  DateTime _now = DateTime.now();
  String _appVersion = '1.1.0';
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
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          TodayScreen(now: _now, appVersion: _appVersion),
          CalendarScreen(now: _now),
          BangladeshGuideScreen(now: _now),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.wb_sunny_outlined),
            selectedIcon: Icon(Icons.wb_sunny_rounded),
            label: 'আজ',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'পঞ্জিকা',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'বাংলাদেশ',
          ),
        ],
      ),
    );
  }
}
