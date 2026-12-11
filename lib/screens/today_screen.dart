import 'dart:math' as math;

import 'package:bangla_date/calendar/bangla_date.dart';
import 'package:bangla_date/data/bangladesh_data.dart';
import 'package:bangla_date/theme/warm_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({
    super.key,
    required this.now,
    required this.appVersion,
  });

  final DateTime now;
  final String appVersion;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen>
    with TickerProviderStateMixin {
  late final AnimationController _glowController;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )..repeat();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
  }

  @override
  void dispose() {
    _glowController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _onHeroTap() {
    HapticFeedback.lightImpact();
    _pulseController.forward(from: 0);
  }

  String _countdownLabel(DateTime today, DatedEvent event) {
    final todayOnly = DateTime(today.year, today.month, today.day);
    final startOnly = DateTime(
      event.startDate.year,
      event.startDate.month,
      event.startDate.day,
    );
    final endOnly = DateTime(
      event.endDate.year,
      event.endDate.month,
      event.endDate.day,
    );

    if (!todayOnly.isBefore(startOnly) && !todayOnly.isAfter(endOnly)) {
      return 'চলছে';
    }
    final diff = startOnly.difference(todayOnly).inDays;
    if (diff == 1) return 'আগামীকাল';
    return '${BanglaDate.toBanglaDigits(diff)} দিন পর';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final warm = theme.extension<WarmColors>()!;
    final colorScheme = theme.colorScheme;
    final banglaDate = BanglaDate.fromGregorian(widget.now);
    final todayEvents = BangladeshCalendarRepository.eventsOn(widget.now);
    final activeSeasons =
        BangladeshCalendarRepository.activeSeasonsOn(widget.now);
    final upcoming =
        BangladeshCalendarRepository.upcomingEvents(widget.now, limit: 5);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          // Warm Hero Date Card
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              final t = _pulseController.value;
              final scale = 1.0 + 0.02 * math.sin(t * math.pi) * (1.0 - t);
              return Transform.scale(scale: scale, child: child);
            },
            child: GestureDetector(
              onTap: _onHeroTap,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: warm.cardBorder),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [warm.heroStart, warm.heroEnd],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.primary.withValues(alpha: 0.08),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: AnimatedBuilder(
                          animation: _glowController,
                          builder: (context, _) {
                            return CustomPaint(
                              painter: _WarmHeroGlowPainter(
                                progress: _glowController.value,
                                primary: colorScheme.primary,
                                tertiary: colorScheme.tertiary,
                                secondary: colorScheme.secondary,
                              ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 28,
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: warm.pillBackground,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: warm.cardBorder),
                              ),
                              child: Text(
                                '${banglaDate.seasonName}কাল',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              banglaDate.formatted,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.w700,
                                height: 1.3,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${BanglaDate.weekdayName(widget.now)} • ${BanglaDate.gregorianFormattedBn(widget.now)}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: warm.mutedText,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              banglaDate.seasonTagline,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.45,
                                color: warm.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Today's Special Day Banner (if any)
          if (todayEvents.isNotEmpty) ...[
            const SizedBox(height: 20),
            _SectionHeader(
              title: 'আজকের বিশেষ দিন',
              subtitle: 'আজকের সরকারি ছুটি ও উৎসব',
              color: colorScheme.primary,
              mutedText: warm.mutedText,
            ),
            const SizedBox(height: 10),
            for (final event in todayEvents) ...[
              _TodayEventBanner(event: event, warm: warm),
              const SizedBox(height: 10),
            ],
          ],

          // Active Seasons in Bangladesh Right Now
          const SizedBox(height: 20),
          _SectionHeader(
            title: 'এই সময়ে বাংলাদেশে',
            subtitle: 'খাবার, ধান চাষ, আবহাওয়া ও প্রকৃতি',
            color: colorScheme.onSurface,
            mutedText: warm.mutedText,
          ),
          const SizedBox(height: 10),
          for (final season in activeSeasons) ...[
            _SeasonalCard(season: season, warm: warm),
            const SizedBox(height: 10),
          ],

          // Upcoming Holidays & Festivals
          const SizedBox(height: 16),
          _SectionHeader(
            title: 'আসন্ন ছুটি ও উৎসব',
            subtitle: 'সরকারি ছুটি, স্কুল ছুটি ও সাংস্কৃতিক দিন',
            color: colorScheme.onSurface,
            mutedText: warm.mutedText,
          ),
          const SizedBox(height: 10),
          for (final event in upcoming) ...[
            _UpcomingEventTile(
              event: event,
              countdown: _countdownLabel(widget.now, event),
              warm: warm,
            ),
            const SizedBox(height: 8),
          ],

          const SizedBox(height: 18),
          Center(
            child: Column(
              children: [
                Text(
                  'বাংলা বর্ষপঞ্জি (সংশোধিত ২০১৯)',
                  style: TextStyle(
                    fontSize: 12,
                    color: warm.mutedText,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: warm.pillBackground,
                    border: Border.all(color: warm.cardBorder),
                  ),
                  child: Text(
                    'v${widget.appVersion}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: warm.mutedText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.mutedText,
  });

  final String title;
  final String subtitle;
  final Color color;
  final Color mutedText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: TextStyle(fontSize: 12.5, color: mutedText),
        ),
      ],
    );
  }
}

class _TodayEventBanner extends StatelessWidget {
  const _TodayEventBanner({required this.event, required this.warm});

  final DatedEvent event;
  final WarmColors warm;

  @override
  Widget build(BuildContext context) {
    final accent = warm.accentForCategory(event.category);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(event.emoji, style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.category.labelBn,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  event.titleBn,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  event.descriptionBn,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: warm.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SeasonalCard extends StatelessWidget {
  const _SeasonalCard({required this.season, required this.warm});

  final SeasonalWindow season;
  final WarmColors warm;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final accent = warm.accentForCategory(season.category);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: warm.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(season.emoji, style: const TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        season.banglaMonthsLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        season.category.labelBn,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: warm.mutedText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  season.titleBn,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  season.descriptionBn,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: warm.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UpcomingEventTile extends StatelessWidget {
  const _UpcomingEventTile({
    required this.event,
    required this.countdown,
    required this.warm,
  });

  final DatedEvent event;
  final String countdown;
  final WarmColors warm;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final accent = warm.accentForCategory(event.category);
    final startBangla = BanglaDate.fromGregorian(event.startDate);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: warm.cardBorder),
      ),
      child: Row(
        children: [
          Text(event.emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.titleBn,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${startBangla.formatted} • ${BanglaDate.gregorianFormattedBn(event.startDate)}${event.isMoonDependent ? ' *' : ''}',
                  style: TextStyle(fontSize: 12, color: warm.mutedText),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              countdown,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WarmHeroGlowPainter extends CustomPainter {
  const _WarmHeroGlowPainter({
    required this.progress,
    required this.primary,
    required this.tertiary,
    required this.secondary,
  });

  final double progress;
  final Color primary;
  final Color tertiary;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    final angle = progress * 2 * math.pi;
    final shortest = size.shortestSide;

    final orb1 = Offset(
      size.width * (0.20 + 0.08 * math.cos(angle)),
      size.height * (0.25 + 0.08 * math.sin(angle)),
    );
    final orb2 = Offset(
      size.width * (0.82 + 0.08 * math.sin(angle + 1.1)),
      size.height * (0.76 + 0.08 * math.cos(angle + 0.7)),
    );

    _drawOrb(canvas, orb1, shortest * 0.75, tertiary.withValues(alpha: 0.16));
    _drawOrb(canvas, orb2, shortest * 0.80, primary.withValues(alpha: 0.14));
  }

  void _drawOrb(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0.0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _WarmHeroGlowPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
