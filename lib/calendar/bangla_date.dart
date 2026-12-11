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

  static const List<String> seasonNames = <String>[
    'গ্রীষ্ম',
    'বর্ষা',
    'শরৎ',
    'হেমন্ত',
    'শীত',
    'বসন্ত',
  ];

  static const List<String> seasonTaglines = <String>[
    'বোশেখের রোদ, কালবৈশাখী আর পাকা আম-লিচুর মিষ্টি ঘ্রাণ',
    'আষাঢ়-শ্রাবণের ঝুম বৃষ্টি, কদম ফুল আর পদ্মা-মেঘনার ইলিশ',
    'নীল আকাশে সাদা মেঘ, নদীর পাড়ে কাশফুল আর শিউলি ভোর',
    'নতুন আমন ধান, নবান্ন উৎসব আর হিমেল সকালের আগমন',
    'ভাপা পিঠা, নতুন খেজুরের রস আর কুয়াশাঢাকা মিষ্টি রোদ',
    'দক্ষিণা বাতাস, পলাশ-শিমুল আর রঙিন ফাল্গুনের উৎসব',
  ];

  /// Full Bengali weekday names indexed by `DateTime.weekday - 1` (Monday = 0).
  static const List<String> weekdayNames = <String>[
    'সোমবার',
    'মঙ্গলবার',
    'বুধবার',
    'বৃহস্পতিবার',
    'শুক্রবার',
    'শনিবার',
    'রবিবার',
  ];

  /// Short Bengali weekday headers starting on Sunday (Bangladesh standard).
  static const List<String> sundayFirstShortWeekdays = <String>[
    'রবি',
    'সোম',
    'মঙ্গল',
    'বুধ',
    'বৃহঃ',
    'শুক্র',
    'শনি',
  ];

  static const List<String> gregorianMonthNamesBn = <String>[
    'জানুয়ারি',
    'ফেব্রুয়ারি',
    'মার্চ',
    'এপ্রিল',
    'মে',
    'জুন',
    'জুলাই',
    'আগস্ট',
    'সেপ্টেম্বর',
    'অক্টোবর',
    'নভেম্বর',
    'ডিসেম্বর',
  ];

  static const List<String> gregorianMonthShortBn = <String>[
    'জানু',
    'ফেব্রু',
    'মার্চ',
    'এপ্রি',
    'মে',
    'জুন',
    'জুলা',
    'আগ',
    'সেপ্টে',
    'অক্টো',
    'নভে',
    'ডিসে',
  ];

  static const List<String> _gregorianMonthShortEn = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String get monthName => monthNames[monthIndex];

  /// Bengali season (ঋতু) corresponding to [monthIndex].
  String get seasonName => seasonNames[monthIndex ~/ 2];

  /// Warm Bengali tagline for the current season.
  String get seasonTagline => seasonTaglines[monthIndex ~/ 2];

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

  /// Returns the number of days in [monthIndex] (0..11) for [banglaYear].
  static int daysInMonth(int banglaYear, int monthIndex) {
    if (monthIndex < 0 || monthIndex > 11) {
      throw RangeError.range(monthIndex, 0, 11, 'monthIndex');
    }
    if (monthIndex <= 5) return 31;
    if (monthIndex == 10) {
      // Falgun falls in Feb-Mar of (banglaYear + 594).
      return isGregorianLeapYear(banglaYear + 594) ? 30 : 29;
    }
    return 30;
  }

  /// Converts a revised Bangladesh Bangla date to a local Gregorian [DateTime].
  static DateTime toGregorian(int banglaYear, int monthIndex, int day) {
    final maxDay = daysInMonth(banglaYear, monthIndex);
    if (day < 1 || day > maxDay) {
      throw RangeError.range(day, 1, maxDay, 'day');
    }

    var offsetDays = day - 1;
    for (var i = 0; i < monthIndex; i++) {
      offsetDays += daysInMonth(banglaYear, i);
    }

    final startOfBanglaYear = DateTime.utc(banglaYear + 593, 4, 14);
    final utcDate = startOfBanglaYear.add(Duration(days: offsetDays));
    return DateTime(utcDate.year, utcDate.month, utcDate.day);
  }

  /// Returns all local Gregorian dates in [banglaYear] / [monthIndex].
  static List<DateTime> gregorianDatesInBanglaMonth(
    int banglaYear,
    int monthIndex,
  ) {
    final total = daysInMonth(banglaYear, monthIndex);
    final firstUtc = DateTime.utc(
      banglaYear + 593,
      4,
      14,
    ).add(
      Duration(
        days: List<int>.generate(
          monthIndex,
          (i) => daysInMonth(banglaYear, i),
        ).fold<int>(0, (sum, len) => sum + len),
      ),
    );

    return List<DateTime>.generate(total, (i) {
      final d = firstUtc.add(Duration(days: i));
      return DateTime(d.year, d.month, d.day);
    });
  }

  /// Bengali weekday name for [date].
  static String weekdayName(DateTime date) => weekdayNames[date.weekday - 1];

  /// Gregorian date formatted in Bengali, e.g. "১১ ডিসেম্বর ২০২৬".
  static String gregorianFormattedBn(DateTime date) {
    final dayBn = toBanglaDigits(date.day);
    final monthBn = gregorianMonthNamesBn[date.month - 1];
    final yearBn = toBanglaDigits(date.year);
    return '$dayBn $monthBn $yearBn';
  }

  /// Short English Gregorian date, e.g. "11 Dec".
  static String gregorianShort(DateTime date) {
    return '${date.day} ${_gregorianMonthShortEn[date.month - 1]}';
  }

  /// Short Bengali Gregorian range for a Bangla month, e.g. "১৬ নভে – ১৫ ডিসে ২০২৬".
  static String gregorianRangeBn(int banglaYear, int monthIndex) {
    final dates = gregorianDatesInBanglaMonth(banglaYear, monthIndex);
    final start = dates.first;
    final end = dates.last;
    final startStr =
        '${toBanglaDigits(start.day)} ${gregorianMonthShortBn[start.month - 1]}';
    final endStr =
        '${toBanglaDigits(end.day)} ${gregorianMonthShortBn[end.month - 1]}';
    if (start.year == end.year) {
      return '$startStr – $endStr ${toBanglaDigits(end.year)}';
    }
    return '$startStr ${toBanglaDigits(start.year)} – $endStr ${toBanglaDigits(end.year)}';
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

    for (var i = 0; i < 12; i++) {
      final length = daysInMonth(banglaYear, i);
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
