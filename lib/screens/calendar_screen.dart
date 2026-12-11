import 'package:bangla_date/calendar/bangla_date.dart';
import 'package:bangla_date/data/bangladesh_data.dart';
import 'package:bangla_date/theme/warm_theme.dart';
import 'package:flutter/material.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.now});

  final DateTime now;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late int _viewYear;
  late int _viewMonthIndex;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final current = BanglaDate.fromGregorian(widget.now);
    _viewYear = current.year;
    _viewMonthIndex = current.monthIndex;
    _selectedDate = DateTime(widget.now.year, widget.now.month, widget.now.day);
  }

  void _previousMonth() {
    setState(() {
      if (_viewMonthIndex == 0) {
        _viewYear -= 1;
        _viewMonthIndex = 11;
      } else {
        _viewMonthIndex -= 1;
      }
      _selectedDate = BanglaDate.toGregorian(_viewYear, _viewMonthIndex, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      if (_viewMonthIndex == 11) {
        _viewYear += 1;
        _viewMonthIndex = 0;
      } else {
        _viewMonthIndex += 1;
      }
      _selectedDate = BanglaDate.toGregorian(_viewYear, _viewMonthIndex, 1);
    });
  }

  void _jumpToToday() {
    final current = BanglaDate.fromGregorian(widget.now);
    setState(() {
      _viewYear = current.year;
      _viewMonthIndex = current.monthIndex;
      _selectedDate =
          DateTime(widget.now.year, widget.now.month, widget.now.day);
    });
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final warm = theme.extension<WarmColors>()!;
    final colorScheme = theme.colorScheme;

    final todayBangla = BanglaDate.fromGregorian(widget.now);
    final isViewingCurrentMonth = _viewYear == todayBangla.year &&
        _viewMonthIndex == todayBangla.monthIndex;

    final dates =
        BanglaDate.gregorianDatesInBanglaMonth(_viewYear, _viewMonthIndex);
    // DateTime.weekday: Mon=1 .. Sat=6, Sun=7. Convert to Sunday=0 .. Saturday=6.
    final leadingEmpty = dates.first.weekday % 7;
    final totalCells = leadingEmpty + dates.length;
    final rowCount = (totalCells / 7).ceil();
    final paddedCells = rowCount * 7;

    final selectedBangla = BanglaDate.fromGregorian(_selectedDate);
    final selectedEvents = BangladeshCalendarRepository.eventsOn(_selectedDate);
    final selectedSeasons =
        BangladeshCalendarRepository.activeSeasonsOn(_selectedDate);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          // Month Navigation Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: warm.cardBorder),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: _previousMonth,
                  icon: const Icon(Icons.chevron_left_rounded),
                  tooltip: 'আগের মাস',
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '${BanglaDate.monthNames[_viewMonthIndex]} ${BanglaDate.toBanglaDigits(_viewYear)}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        BanglaDate.gregorianRangeBn(_viewYear, _viewMonthIndex),
                        style: TextStyle(
                          fontSize: 12,
                          color: warm.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isViewingCurrentMonth)
                  TextButton(
                    onPressed: _jumpToToday,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: const Size(0, 34),
                    ),
                    child: const Text('আজ'),
                  ),
                IconButton(
                  onPressed: _nextMonth,
                  icon: const Icon(Icons.chevron_right_rounded),
                  tooltip: 'পরের মাস',
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Calendar Grid Card
          Container(
            padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: warm.cardBorder),
            ),
            child: Column(
              children: [
                // Weekday Headers (Sun - Sat)
                Row(
                  children: List<Widget>.generate(7, (col) {
                    final isWeekend = col == 5 || col == 6; // Fri, Sat
                    return Expanded(
                      child: Center(
                        child: Text(
                          BanglaDate.sundayFirstShortWeekdays[col],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color:
                                isWeekend ? warm.weekendText : warm.mutedText,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 8),

                // Day Cells
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: paddedCells,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 4,
                    childAspectRatio: 0.88,
                  ),
                  itemBuilder: (context, index) {
                    if (index < leadingEmpty ||
                        index >= leadingEmpty + dates.length) {
                      return const SizedBox.shrink();
                    }

                    final banglaDay = index - leadingEmpty + 1;
                    final gDate = dates[banglaDay - 1];
                    final isToday = _isSameDay(gDate, widget.now);
                    final isSelected = _isSameDay(gDate, _selectedDate);
                    final isWeekend = gDate.weekday == DateTime.friday ||
                        gDate.weekday == DateTime.saturday;
                    final events = BangladeshCalendarRepository.eventsOn(gDate);

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedDate = gDate;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected
                              ? colorScheme.primary
                              : isToday
                                  ? colorScheme.primary.withValues(alpha: 0.10)
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          border: isToday && !isSelected
                              ? Border.all(
                                  color: colorScheme.primary,
                                  width: 1.5,
                                )
                              : null,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              BanglaDate.toBanglaDigits(banglaDay),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? colorScheme.onPrimary
                                    : isWeekend
                                        ? warm.weekendText
                                        : colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              '${gDate.day}',
                              style: TextStyle(
                                fontSize: 10,
                                color: isSelected
                                    ? colorScheme.onPrimary
                                        .withValues(alpha: 0.85)
                                    : warm.mutedText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            if (events.isNotEmpty)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: events.take(3).map((e) {
                                  return Container(
                                    width: 5,
                                    height: 5,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isSelected
                                          ? colorScheme.onPrimary
                                          : warm.accentForCategory(e.category),
                                    ),
                                  );
                                }).toList(),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                // Legend
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _LegendDot(
                      color: warm.govtHolidayAccent,
                      label: 'সরকারি ছুটি',
                      mutedText: warm.mutedText,
                    ),
                    const SizedBox(width: 14),
                    _LegendDot(
                      color: warm.schoolHolidayAccent,
                      label: 'স্কুল ছুটি',
                      mutedText: warm.mutedText,
                    ),
                    const SizedBox(width: 14),
                    _LegendDot(
                      color: warm.culturalAccent,
                      label: 'উৎসব',
                      mutedText: warm.mutedText,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Selected Day Details Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: warm.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        selectedBangla.formatted,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: warm.pillBackground,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        selectedBangla.seasonName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${BanglaDate.weekdayName(_selectedDate)} • ${BanglaDate.gregorianFormattedBn(_selectedDate)}',
                  style: TextStyle(fontSize: 13.5, color: warm.mutedText),
                ),
                const SizedBox(height: 14),
                if (selectedEvents.isEmpty)
                  Text(
                    'এই দিনে কোনো নির্ধারিত সরকারি ছুটি বা উৎসব নেই।',
                    style: TextStyle(fontSize: 13.5, color: warm.mutedText),
                  )
                else ...[
                  for (final event in selectedEvents) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(event.emoji, style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${event.titleBn}${event.isMoonDependent ? ' *' : ''}',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: warm.accentForCategory(event.category),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                event.descriptionBn,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: warm.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
                if (selectedSeasons.isNotEmpty) ...[
                  Divider(color: warm.cardBorder, height: 22),
                  Text(
                    'এই সময়ের মৌসুমি তথ্য',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: selectedSeasons.map((s) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: warm.pillBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: warm.cardBorder),
                        ),
                        child: Text(
                          '${s.emoji} ${s.titleBn}',
                          style: TextStyle(
                            fontSize: 12,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
    required this.mutedText,
  });

  final Color color;
  final String label;
  final Color mutedText;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(fontSize: 11.5, color: mutedText)),
      ],
    );
  }
}
