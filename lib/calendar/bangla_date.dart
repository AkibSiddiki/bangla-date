/// Revised Bangladesh Bangla calendar (Bangla Academy 2019 revision).
class BanglaDate {
  const BanglaDate({
    required this.day,
    required this.monthIndex,
    required this.year,
  });

  /// Day of the Bangla month (1-based).
  final int day;

  /// Month index (0 = Boishakh, 11 = Chaitra).
  final int monthIndex;

  /// Bangabda year.
  final int year;

  static const List<String> monthNames = <String>[
    'বৈশাখ',
    'জ্যৈষ্ঠ',
    'আষাঢ়',
    'শ্রাবণ',
    'ভাদ্র',
    'আশ্বিন',
    'কার্তিক',
    'অগ্রহায়ণ',
    'পৌষ',
    'মাঘ',
    'ফাল্গুন',
    'চৈত্র',
  ];

  static const List<String> _banglaDigits = <String>[
    '০',
    '১',
    '২',
    '৩',
    '৪',
    '৫',
    '৬',
    '৭',
    '৮',
    '৯',
  ];

  String get monthName => monthNames[monthIndex];

  /// Formatted Bengali date, e.g. "২৬ অগ্রহায়ণ ১৪৩৩".
  String get formatted =>
      '${toBanglaDigits(day)} $monthName ${toBanglaDigits(year)}';

  /// Converts a non-negative integer into Bengali numerals.
  static String toBanglaDigits(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final code = digits.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        buffer.write(_banglaDigits[code - 48]);
      } else {
        buffer.writeCharCode(code);
      }
    }
    return buffer.toString();
  }

  /// Returns true if [year] is a Gregorian leap year.
  static bool isGregorianLeapYear(int year) {
    return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
  }

  /// Converts a local Gregorian [date] to the revised Bangladesh Bangla date.
  factory BanglaDate.fromGregorian(DateTime date) {
    final localDay = DateTime.utc(date.year, date.month, date.day);
    final pohelaBoishakhThisYear = DateTime.utc(date.year, 4, 14);

    final int startYear;
    if (!localDay.isBefore(pohelaBoishakhThisYear)) {
      startYear = date.year;
    } else {
      startYear = date.year - 1;
    }

    final banglaYear = startYear - 593;
    final startOfBanglaYear = DateTime.utc(startYear, 4, 14);
    var remainingDays = localDay.difference(startOfBanglaYear).inDays;

    // 2019 Bangla Academy revision:
    // Boishakh..Ashwin (0..5) = 31 days
    // Kartik..Chaitra (6..11) = 30 days, except Falgun (10) = 29 (30 in leap year startYear + 1).
    final falgunDays = isGregorianLeapYear(startYear + 1) ? 30 : 29;
    final monthLengths = <int>[
      31, // Boishakh
      31, // Jyoishtho
      31, // Asharh
      31, // Srabon
      31, // Bhadro
      31, // Ashwin
      30, // Kartik
      30, // Ogrohayon
      30, // Poush
      30, // Magh
      falgunDays, // Falgun
      30, // Chaitra
    ];

    for (var i = 0; i < monthLengths.length; i++) {
      final length = monthLengths[i];
      if (remainingDays < length) {
        return BanglaDate(
          day: remainingDays + 1,
          monthIndex: i,
          year: banglaYear,
        );
      }
      remainingDays -= length;
    }

    // Defensive fallback (should never be reached for valid calendar dates).
    return BanglaDate(day: 1, monthIndex: 0, year: banglaYear + 1);
  }
}
