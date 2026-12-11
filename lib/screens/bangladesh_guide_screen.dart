import 'package:bangla_date/calendar/bangla_date.dart';
import 'package:bangla_date/data/bangladesh_data.dart';
import 'package:bangla_date/theme/warm_theme.dart';
import 'package:flutter/material.dart';

class BangladeshGuideScreen extends StatefulWidget {
  const BangladeshGuideScreen({super.key, required this.now});

  final DateTime now;

  @override
  State<BangladeshGuideScreen> createState() => _BangladeshGuideScreenState();
}

class _BangladeshGuideScreenState extends State<BangladeshGuideScreen> {
  EventCategory? _selectedFilter;

  bool _matches(EventCategory category) =>
      _selectedFilter == null || _selectedFilter == category;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final warm = theme.extension<WarmColors>()!;
    final colorScheme = theme.colorScheme;

    final govt2026 = BangladeshCalendarRepository.govtHolidaysForYear(2026);
    final govt2027 = BangladeshCalendarRepository.govtHolidaysForYear(2027);
    final schoolHolidays = BangladeshCalendarRepository.allSchoolHolidays;
    final cultural =
        BangladeshCalendarRepository.culturalEventsForYear(widget.now.year);

    final foodSeasons = BangladeshCalendarRepository.allSeasonalWindows
        .where((w) => w.category == EventCategory.food)
        .toList();
    final riceSeasons = BangladeshCalendarRepository.allSeasonalWindows
        .where((w) => w.category == EventCategory.agriculture)
        .toList();
    final weatherSeasons = BangladeshCalendarRepository.allSeasonalWindows
        .where((w) => w.category == EventCategory.weather)
        .toList();

    return SafeArea(
      child: Column(
        children: [
          // Filter Chips Bar
          SizedBox(
            height: 58,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              children: [
                _FilterChip(
                  label: 'সব',
                  selected: _selectedFilter == null,
                  onTap: () => setState(() => _selectedFilter = null),
                  warm: warm,
                ),
                for (final cat in EventCategory.values) ...[
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: cat.labelBn,
                    selected: _selectedFilter == cat,
                    onTap: () => setState(() => _selectedFilter = cat),
                    warm: warm,
                  ),
                ],
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
              children: [
                if (_matches(EventCategory.food)) ...[
                  _GuideSectionTitle(
                    title: 'খাবার ও মৌসুমি ফল',
                    subtitle: 'ভাপা পিঠা, রাজশাহীর আম, লিচু ও ইলিশের সময়',
                    color: colorScheme.onSurface,
                    mutedText: warm.mutedText,
                  ),
                  const SizedBox(height: 10),
                  for (final w in foodSeasons) ...[
                    _GuideSeasonCard(window: w, warm: warm, now: widget.now),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 14),
                ],

                if (_matches(EventCategory.agriculture)) ...[
                  _GuideSectionTitle(
                    title: 'ধান চাষ ও কৃষি পঞ্জিকা',
                    subtitle: 'বোরো, আউশ ও আমন ধান রোপণ ও কাটার সময়',
                    color: colorScheme.onSurface,
                    mutedText: warm.mutedText,
                  ),
                  const SizedBox(height: 10),
                  for (final w in riceSeasons) ...[
                    _GuideSeasonCard(window: w, warm: warm, now: widget.now),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 14),
                ],

                if (_matches(EventCategory.weather)) ...[
                  _GuideSectionTitle(
                    title: 'বৃষ্টি ও বাংলাদেশের ষড়ঋতু',
                    subtitle: 'কবে বৃষ্টি নামে, বর্ষাকাল, শরৎ, শীত ও বসন্ত',
                    color: colorScheme.onSurface,
                    mutedText: warm.mutedText,
                  ),
                  const SizedBox(height: 10),
                  for (final w in weatherSeasons) ...[
                    _GuideSeasonCard(window: w, warm: warm, now: widget.now),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 14),
                ],

                if (_matches(EventCategory.schoolHoliday)) ...[
                  _GuideSectionTitle(
                    title: 'স্কুল ও কলেজের ছুটি (২০২৬)',
                    subtitle: 'মাউশি (DSHE) নির্ধারিত প্রধান ছুটির সময়সূচি',
                    color: colorScheme.onSurface,
                    mutedText: warm.mutedText,
                  ),
                  const SizedBox(height: 10),
                  for (final e in schoolHolidays) ...[
                    _DatedGuideCard(event: e, warm: warm),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 14),
                ],

                if (_matches(EventCategory.cultural)) ...[
                  _GuideSectionTitle(
                    title: 'বাঙালির উৎসব ও সংস্কৃতি',
                    subtitle: 'সাকরাইন, বইমেলা, পহেলা ফাল্গুন, বৈশাখ ও নবান্ন',
                    color: colorScheme.onSurface,
                    mutedText: warm.mutedText,
                  ),
                  const SizedBox(height: 10),
                  for (final e in cultural) ...[
                    _DatedGuideCard(event: e, warm: warm),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 14),
                ],

                if (_matches(EventCategory.govtHoliday)) ...[
                  _GuideSectionTitle(
                    title: 'সরকারি ছুটির তালিকা (২০২৬)',
                    subtitle: '* চিহ্নিত ধর্মীয় ছুটি চাঁদ দেখার ওপর নির্ভরশীল',
                    color: colorScheme.onSurface,
                    mutedText: warm.mutedText,
                  ),
                  const SizedBox(height: 10),
                  for (final e in govt2026) ...[
                    _DatedGuideCard(event: e, warm: warm),
                    const SizedBox(height: 8),
                  ],
                  const SizedBox(height: 18),
                  _GuideSectionTitle(
                    title: 'সরকারি ছুটির তালিকা (২০২৭)',
                    subtitle: '* চিহ্নিত ধর্মীয় ছুটি চাঁদ দেখার ওপর নির্ভরশীল',
                    color: colorScheme.onSurface,
                    mutedText: warm.mutedText,
                  ),
                  const SizedBox(height: 10),
                  for (final e in govt2027) ...[
                    _DatedGuideCard(event: e, warm: warm),
                    const SizedBox(height: 8),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.warm,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final WarmColors warm;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? colorScheme.primary : colorScheme.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? colorScheme.primary : warm.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? colorScheme.onPrimary : colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _GuideSectionTitle extends StatelessWidget {
  const _GuideSectionTitle({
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

class _GuideSeasonCard extends StatelessWidget {
  const _GuideSeasonCard({
    required this.window,
    required this.warm,
    required this.now,
  });

  final SeasonalWindow window;
  final WarmColors warm;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final accent = warm.accentForCategory(window.category);
    final isNow = window.isActiveOn(now);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isNow ? accent.withValues(alpha: 0.5) : warm.cardBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(window.emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      window.titleBn,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      window.subtitleBn,
                      style: TextStyle(fontSize: 12, color: warm.mutedText),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isNow ? 'এখন চলছে' : window.banglaMonthsLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            window.descriptionBn,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: warm.mutedText,
            ),
          ),
          if (window.details.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: warm.pillBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: window.details.map((line) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• $line',
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DatedGuideCard extends StatelessWidget {
  const _DatedGuideCard({required this.event, required this.warm});

  final DatedEvent event;
  final WarmColors warm;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final accent = warm.accentForCategory(event.category);
    final startBangla = BanglaDate.fromGregorian(event.startDate);
    final dateText = event.isMultiDay
        ? '${BanglaDate.gregorianFormattedBn(event.startDate)} – ${BanglaDate.gregorianFormattedBn(event.endDate)}'
        : BanglaDate.gregorianFormattedBn(event.startDate);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: warm.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(event.emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${event.titleBn}${event.isMoonDependent ? ' *' : ''}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${startBangla.formatted} • $dateText',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  event.descriptionBn,
                  style: TextStyle(
                    fontSize: 12.5,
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
