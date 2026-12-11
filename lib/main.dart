import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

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
          surface: Color(0xFFF4F6FB),
          onSurface: Color(0xFF0F172A),
          primary: Color(0xFF0F172A),
          onPrimary: Color(0xFFF4F6FB),
          error: Color(0xFFB00020),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F6FB),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          surface: Color(0xFF07090E),
          onSurface: Color(0xFFF8FAFC),
          primary: Color(0xFFF8FAFC),
          onPrimary: Color(0xFF07090E),
          error: Color(0xFFCF6679),
        ),
        scaffoldBackgroundColor: const Color(0xFF07090E),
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

class _HomeScreenState extends State<HomeScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  final AndroidInstaller _installer = AndroidInstaller();
  final GitHubUpdater _updater = GitHubUpdater();

  late final AnimationController _ambientController;
  DateTime _now = DateTime.now();
  String _appVersion = '1.0.0';
  Timer? _midnightTimer;
  bool _updateDialogShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
    _scheduleMidnightRefresh();
    _initAppAndCheckUpdates();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ambientController.dispose();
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Animated ambient mesh gradient + subtle geometric rings
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _ambientController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _ModernAmbientPainter(
                    progress: _ambientController.value,
                    isDark: isDark,
                  ),
                );
              },
            ),
          ),

          // Minimal foreground content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: [
                  const Spacer(),
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 28,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(32),
                            color: (isDark ? Colors.white : Colors.white)
                                .withValues(alpha: isDark ? 0.06 : 0.58),
                            border: Border.all(
                              color: (isDark ? Colors.white : Colors.black)
                                  .withValues(alpha: isDark ? 0.12 : 0.07),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(
                                  alpha: isDark ? 0.35 : 0.06,
                                ),
                                blurRadius: 40,
                                offset: const Offset(0, 16),
                              ),
                            ],
                          ),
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
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: onSurface.withValues(alpha: 0.05),
                      border: Border.all(
                        color: onSurface.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Text(
                      'v$_appVersion',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                        color: onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModernAmbientPainter extends CustomPainter {
  const _ModernAmbientPainter({
    required this.progress,
    required this.isDark,
  });

  final double progress;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final angle = progress * 2 * math.pi;
    final center = Offset(size.width / 2, size.height / 2);
    final shortest = size.shortestSide;

    // 1. Drifting aurora orbs
    final orb1Center = Offset(
      size.width * (0.28 + 0.12 * math.cos(angle)),
      size.height * (0.30 + 0.10 * math.sin(angle)),
    );
    final orb2Center = Offset(
      size.width * (0.72 + 0.12 * math.sin(angle + 1.2)),
      size.height * (0.65 + 0.10 * math.cos(angle + 0.8)),
    );
    final orb3Center = Offset(
      size.width * (0.50 + 0.14 * math.sin(angle * 0.5 + 2.4)),
      size.height * (0.48 + 0.12 * math.cos(angle * 0.5 + 1.5)),
    );

    _drawGlowOrb(
      canvas,
      orb1Center,
      shortest * 0.72,
      isDark
          ? const Color(0xFF00D4AA).withValues(alpha: 0.22)
          : const Color(0xFF14B8A6).withValues(alpha: 0.18),
    );
    _drawGlowOrb(
      canvas,
      orb2Center,
      shortest * 0.78,
      isDark
          ? const Color(0xFF6366F1).withValues(alpha: 0.24)
          : const Color(0xFF6366F1).withValues(alpha: 0.16),
    );
    _drawGlowOrb(
      canvas,
      orb3Center,
      shortest * 0.62,
      isDark
          ? const Color(0xFF38BDF8).withValues(alpha: 0.16)
          : const Color(0xFF0EA5E9).withValues(alpha: 0.14),
    );

    // 2. Subtle architectural dot grid
    final dotPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(
        alpha: isDark ? 0.045 : 0.04,
      );
    const spacing = 28.0;
    for (double x = spacing / 2; x < size.width; x += spacing) {
      for (double y = spacing / 2; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.0, dotPaint);
      }
    }

    // 3. Subtle concentric orbital rings around the center
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = (isDark ? Colors.white : Colors.black).withValues(
        alpha: isDark ? 0.05 : 0.04,
      );

    canvas.drawCircle(center, shortest * 0.42, ringPaint);
    canvas.drawCircle(center, shortest * 0.62, ringPaint);
  }

  void _drawGlowOrb(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0.0)],
        stops: const [0.0, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _ModernAmbientPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isDark != isDark;
  }
}
