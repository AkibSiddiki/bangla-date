import 'package:bangla_date/calendar/bangla_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BanglaDate (2019 revised Bangladesh calendar)', () {
    test('formats 2026-12-11 as ২৬ অগ্রহায়ণ ১৪৩৩', () {
      final date = BanglaDate.fromGregorian(DateTime(2026, 12, 11));
      expect(date.day, 26);
      expect(date.monthIndex, 7);
      expect(date.monthName, 'অগ্রহায়ণ');
      expect(date.seasonName, 'হেমন্ত');
      expect(date.year, 1433);
      expect(date.formatted, '২৬ অগ্রহায়ণ ১৪৩৩');
    });

    test('handles Pohela Boishakh and Chaitra rollover', () {
      final chaitraEnd = BanglaDate.fromGregorian(DateTime(2026, 4, 13));
      expect(chaitraEnd.formatted, '৩০ চৈত্র ১৪৩২');

      final pohelaBoishakh = BanglaDate.fromGregorian(DateTime(2026, 4, 14));
      expect(pohelaBoishakh.formatted, '১ বৈশাখ ১৪৩৩');
    });

    test('handles 29-day Falgun in non-leap Gregorian year', () {
      // Bangla year 1433 runs Apr 14, 2026 - Apr 13, 2027 (2027 is non-leap).
      final falgun29 = BanglaDate.fromGregorian(DateTime(2027, 3, 14));
      expect(falgun29.formatted, '২৯ ফাল্গুন ১৪৩৩');

      final chaitra1 = BanglaDate.fromGregorian(DateTime(2027, 3, 15));
      expect(chaitra1.formatted, '১ চৈত্র ১৪৩৩');
    });

    test('handles 30-day Falgun in leap Gregorian year', () {
      // Bangla year 1430 runs Apr 14, 2023 - Apr 13, 2024 (2024 is leap).
      final falgun30 = BanglaDate.fromGregorian(DateTime(2024, 3, 14));
      expect(falgun30.formatted, '৩০ ফাল্গুন ১৪৩০');

      final chaitra1 = BanglaDate.fromGregorian(DateTime(2024, 3, 15));
      expect(chaitra1.formatted, '১ চৈত্র ১৪৩০');
    });

    test('evaluates Gregorian leap year rules accurately', () {
      expect(BanglaDate.isGregorianLeapYear(2024), isTrue);
      expect(BanglaDate.isGregorianLeapYear(2000), isTrue);
      expect(BanglaDate.isGregorianLeapYear(1900), isFalse);
      expect(BanglaDate.isGregorianLeapYear(2026), isFalse);
    });

    test('round-trips toGregorian and fromGregorian across leap and non-leap years', () {
      final samples = <DateTime>[
        DateTime(2024, 2, 29),
        DateTime(2024, 3, 14),
        DateTime(2024, 3, 15),
        DateTime(2024, 4, 14),
        DateTime(2026, 12, 11),
        DateTime(2027, 3, 14),
        DateTime(2027, 3, 15),
      ];

      for (final g in samples) {
        final b = BanglaDate.fromGregorian(g);
        final roundTrip = BanglaDate.toGregorian(b.year, b.monthIndex, b.day);
        expect(roundTrip, g);
      }

      expect(BanglaDate.daysInMonth(1430, 10), 30); // Falgun 2024 (leap)
      expect(BanglaDate.daysInMonth(1433, 10), 29); // Falgun 2027 (non-leap)
      expect(BanglaDate.weekdayName(DateTime(2026, 12, 11)), 'শুক্রবার');
    });
  });
}
