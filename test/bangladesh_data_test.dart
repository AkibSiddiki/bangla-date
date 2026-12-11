import 'package:bangla_date/data/bangladesh_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BangladeshCalendarRepository', () {
    test('includes 2026 and 2027 government holidays', () {
      final holidays2026 = BangladeshCalendarRepository.govtHolidaysForYear(2026);
      final holidays2027 = BangladeshCalendarRepository.govtHolidaysForYear(2027);

      expect(holidays2026.length, greaterThanOrEqualTo(15));
      expect(holidays2027.length, greaterThanOrEqualTo(16));

      final victory2026 =
          BangladeshCalendarRepository.eventsOn(DateTime(2026, 12, 16));
      expect(
        victory2026.any((e) => e.category == EventCategory.govtHoliday),
        isTrue,
      );
    });

    test('includes 2026 DSHE school vacation blocks', () {
      final winterBreak =
          BangladeshCalendarRepository.eventsOn(DateTime(2026, 12, 22));
      expect(
        winterBreak.any((e) => e.category == EventCategory.schoolHoliday),
        isTrue,
      );
    });

    test('returns winter pitha and Aman harvest in December', () {
      final dec11 =
          BangladeshCalendarRepository.activeSeasonsOn(DateTime(2026, 12, 11));
      final titles = dec11.map((s) => s.titleBn).toList();

      expect(titles.any((t) => t.contains('ভাপা পিঠা')), isTrue);
      expect(titles.any((t) => t.contains('আমন ধান কাটা')), isTrue);
    });

    test('returns mango season and monsoon rain in mid-June', () {
      final june15 =
          BangladeshCalendarRepository.activeSeasonsOn(DateTime(2026, 6, 15));
      final titles = june15.map((s) => s.titleBn).toList();

      expect(titles.any((t) => t.contains('আমের মৌসুম')), isTrue);
      expect(titles.any((t) => t.contains('বর্ষাকাল')), isTrue);
    });
  });
}
