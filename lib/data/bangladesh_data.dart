import 'package:flutter/material.dart';

/// Categories for Bangladesh-specific calendar events and seasonal guides.
enum EventCategory {
  govtHoliday,
  schoolHoliday,
  cultural,
  food,
  agriculture,
  weather,
}

extension EventCategoryX on EventCategory {
  String get labelBn {
    switch (this) {
      case EventCategory.govtHoliday:
        return 'সরকারি ছুটি';
      case EventCategory.schoolHoliday:
        return 'স্কুল ছুটি';
      case EventCategory.cultural:
        return 'উৎসব ও সংস্কৃতি';
      case EventCategory.food:
        return 'খাবার ও ফল';
      case EventCategory.agriculture:
        return 'ধান ও কৃষি';
      case EventCategory.weather:
        return 'বৃষ্টি ও ঋতু';
    }
  }

  IconData get icon {
    switch (this) {
      case EventCategory.govtHoliday:
        return Icons.flag_rounded;
      case EventCategory.schoolHoliday:
        return Icons.school_rounded;
      case EventCategory.cultural:
        return Icons.celebration_rounded;
      case EventCategory.food:
        return Icons.restaurant_rounded;
      case EventCategory.agriculture:
        return Icons.grass_rounded;
      case EventCategory.weather:
        return Icons.water_drop_rounded;
    }
  }
}

/// A dated holiday, school break, or cultural event in Bangladesh.
class DatedEvent {
  const DatedEvent({
    required this.titleBn,
    required this.titleEn,
    required this.descriptionBn,
    required this.category,
    required this.startDate,
    required this.endDate,
    required this.emoji,
    this.isMoonDependent = false,
  });

  final String titleBn;
  final String titleEn;
  final String descriptionBn;
  final EventCategory category;
  final DateTime startDate;
  final DateTime endDate;
  final String emoji;
  final bool isMoonDependent;

  bool occursOn(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final s = DateTime(startDate.year, startDate.month, startDate.day);
    final e = DateTime(endDate.year, endDate.month, endDate.day);
    return !d.isBefore(s) && !d.isAfter(e);
  }

  bool get isMultiDay =>
      startDate.year != endDate.year ||
      startDate.month != endDate.month ||
      startDate.day != endDate.day;
}

/// A recurring annual seasonal window (food, rice cultivation, or weather).
class SeasonalWindow {
  const SeasonalWindow({
    required this.titleBn,
    required this.subtitleBn,
    required this.descriptionBn,
    required this.category,
    required this.emoji,
    required this.startMonth,
    required this.startDay,
    required this.endMonth,
    required this.endDay,
    required this.banglaMonthsLabel,
    this.details = const <String>[],
  });

  final String titleBn;
  final String subtitleBn;
  final String descriptionBn;
  final EventCategory category;
  final String emoji;
  final int startMonth;
  final int startDay;
  final int endMonth;
  final int endDay;
  final String banglaMonthsLabel;
  final List<String> details;

  /// Returns true if [date] falls inside this annual window (supports year wrap-around).
  bool isActiveOn(DateTime date) {
    final md = date.month * 100 + date.day;
    final startMd = startMonth * 100 + startDay;
    final endMd = endMonth * 100 + endDay;

    if (startMd <= endMd) {
      return md >= startMd && md <= endMd;
    }
    // Wrap-around across Dec -> Jan (e.g. Nov 16 -> Feb 13).
    return md >= startMd || md <= endMd;
  }
}

/// Curated offline repository of Bangladesh holidays, school breaks, festivals,
/// seasonal foods, rice cultivation cycles, and monsoon/weather windows.
class BangladeshCalendarRepository {
  BangladeshCalendarRepository._();

  static final List<DatedEvent> _fixedGovtHolidays = <DatedEvent>[
    // 2026 Official Bangladesh Government Holidays
    DatedEvent(
      titleBn: 'শব-ই-বরাত',
      titleEn: 'Shab-e-Barat',
      descriptionBn: 'পবিত্র শব-ই-বরাত উপলক্ষে সরকারি ছুটি।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2026, 2, 4),
      endDate: DateTime(2026, 2, 4),
      emoji: '🕌',
      isMoonDependent: true,
    ),
    DatedEvent(
      titleBn: 'শহীদ দিবস ও আন্তর্জাতিক মাতৃভাষা দিবস',
      titleEn: 'Shaheed Day & International Mother Language Day',
      descriptionBn: 'ভাষা শহীদদের স্মরণে জাতীয় শোক ও শ্রদ্ধা দিবস।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2026, 2, 21),
      endDate: DateTime(2026, 2, 21),
      emoji: '🏛️',
    ),
    DatedEvent(
      titleBn: 'শব-ই-কদর',
      titleEn: 'Shab-e-Qadr',
      descriptionBn: 'পবিত্র লাইলাতুল কদর উপলক্ষে সরকারি ছুটি।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2026, 3, 17),
      endDate: DateTime(2026, 3, 17),
      emoji: '🌙',
      isMoonDependent: true,
    ),
    DatedEvent(
      titleBn: 'ঈদ-উল-ফিতর',
      titleEn: 'Eid-ul-Fitr',
      descriptionBn: 'পবিত্র ঈদ-উল-ফিতর উপলক্ষে ৫ দিনের সরকারি ছুটি।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2026, 3, 19),
      endDate: DateTime(2026, 3, 23),
      emoji: '🌙',
      isMoonDependent: true,
    ),
    DatedEvent(
      titleBn: 'স্বাধীনতা ও জাতীয় দিবস',
      titleEn: 'Independence & National Day',
      descriptionBn: 'বাংলাদেশের মহান স্বাধীনতা ও জাতীয় দিবস।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2026, 3, 26),
      endDate: DateTime(2026, 3, 26),
      emoji: '🇧🇩',
    ),
    DatedEvent(
      titleBn: 'পহেলা বৈশাখ (বাংলা নববর্ষ)',
      titleEn: 'Pohela Boishakh',
      descriptionBn: 'বাংলা নববর্ষের প্রথম দিন, সারাদেশে বর্ষবরণ উৎসব।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2026, 4, 14),
      endDate: DateTime(2026, 4, 14),
      emoji: '🎉',
    ),
    DatedEvent(
      titleBn: 'মে দিবস ও বুদ্ধ পূর্ণিমা',
      titleEn: 'May Day & Buddha Purnima',
      descriptionBn: 'আন্তর্জাতিক শ্রমিক দিবস ও পবিত্র বুদ্ধ পূর্ণিমা।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2026, 5, 1),
      endDate: DateTime(2026, 5, 1),
      emoji: '🪷',
      isMoonDependent: true,
    ),
    DatedEvent(
      titleBn: 'ঈদ-উল-আযহা',
      titleEn: 'Eid-ul-Adha',
      descriptionBn: 'পবিত্র ঈদ-উল-আযহা উপলক্ষে ৬ দিনের সরকারি ছুটি।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2026, 5, 25),
      endDate: DateTime(2026, 5, 30),
      emoji: '🕌',
      isMoonDependent: true,
    ),
    DatedEvent(
      titleBn: 'পবিত্র আশুরা',
      titleEn: 'Ashura',
      descriptionBn: '১০ মহররম পবিত্র আশুরা উপলক্ষে সরকারি ছুটি।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2026, 6, 26),
      endDate: DateTime(2026, 6, 26),
      emoji: '🌙',
      isMoonDependent: true,
    ),
    DatedEvent(
      titleBn: 'জুলাই গণঅভ্যুত্থান দিবস',
      titleEn: 'July Mass Uprising Day',
      descriptionBn: '৫ আগস্ট জুলাই গণঅভ্যুত্থান স্মরণে সরকারি ছুটি।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2026, 8, 5),
      endDate: DateTime(2026, 8, 5),
      emoji: '🇧🇩',
    ),
    DatedEvent(
      titleBn: 'ঈদ-ই-মিলাদুন্নবী (সা.)',
      titleEn: 'Eid-e-Milad-un-Nabi',
      descriptionBn: 'পবিত্র ঈদ-ই-মিলাদুন্নবী (সা.) উপলক্ষে সরকারি ছুটি।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2026, 8, 25),
      endDate: DateTime(2026, 8, 25),
      emoji: '🕌',
      isMoonDependent: true,
    ),
    DatedEvent(
      titleBn: 'শুভ জন্মাষ্টমী',
      titleEn: 'Janmashtami',
      descriptionBn: 'শ্রীকৃষ্ণের জন্মাষ্টমী উপলক্ষে সরকারি ছুটি।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2026, 9, 4),
      endDate: DateTime(2026, 9, 4),
      emoji: '🪔',
      isMoonDependent: true,
    ),
    DatedEvent(
      titleBn: 'দুর্গাপূজা (নবমী ও বিজয়া দশমী)',
      titleEn: 'Durga Puja',
      descriptionBn: 'শারদীয় দুর্গাপূজার মহানবমী ও বিজয়া দশমী।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2026, 10, 20),
      endDate: DateTime(2026, 10, 21),
      emoji: '🌺',
      isMoonDependent: true,
    ),
    DatedEvent(
      titleBn: 'মহান বিজয় দিবস',
      titleEn: 'Victory Day',
      descriptionBn: '১৯৭১ সালের মহান মুক্তিযুদ্ধে বিজয়ের দিন।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2026, 12, 16),
      endDate: DateTime(2026, 12, 16),
      emoji: '🇧🇩',
    ),
    DatedEvent(
      titleBn: 'বড়দিন (যিশু খ্রিস্টের জন্মদিন)',
      titleEn: 'Christmas Day',
      descriptionBn: 'খ্রিস্টান ধর্মাবলম্বীদের প্রধান উৎসব বড়দিন।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2026, 12, 25),
      endDate: DateTime(2026, 12, 25),
      emoji: '🎄',
    ),

    // 2027 Official Bangladesh Government Holidays
    DatedEvent(
      titleBn: 'শব-ই-বরাত',
      titleEn: 'Shab-e-Barat',
      descriptionBn: 'পবিত্র শব-ই-বরাত উপলক্ষে সরকারি ছুটি।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2027, 1, 24),
      endDate: DateTime(2027, 1, 24),
      emoji: '🕌',
      isMoonDependent: true,
    ),
    DatedEvent(
      titleBn: 'শহীদ দিবস ও আন্তর্জাতিক মাতৃভাষা দিবস',
      titleEn: 'Shaheed Day & International Mother Language Day',
      descriptionBn: 'ভাষা শহীদদের স্মরণে জাতীয় শোক ও শ্রদ্ধা দিবস।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2027, 2, 21),
      endDate: DateTime(2027, 2, 21),
      emoji: '🏛️',
    ),
    DatedEvent(
      titleBn: 'জুমাতুল বিদা',
      titleEn: "Jumu'atul-Wida",
      descriptionBn: 'পবিত্র রমজান মাসের শেষ শুক্রবার।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2027, 3, 5),
      endDate: DateTime(2027, 3, 5),
      emoji: '🕌',
      isMoonDependent: true,
    ),
    DatedEvent(
      titleBn: 'শব-ই-কদর',
      titleEn: 'Shab-e-Qadr',
      descriptionBn: 'পবিত্র লাইলাতুল কদর উপলক্ষে সরকারি ছুটি।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2027, 3, 7),
      endDate: DateTime(2027, 3, 7),
      emoji: '🌙',
      isMoonDependent: true,
    ),
    DatedEvent(
      titleBn: 'ঈদ-উল-ফিতর',
      titleEn: 'Eid-ul-Fitr',
      descriptionBn: 'পবিত্র ঈদ-উল-ফিতর উপলক্ষে ৫ দিনের সরকারি ছুটি।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2027, 3, 8),
      endDate: DateTime(2027, 3, 12),
      emoji: '🌙',
      isMoonDependent: true,
    ),
    DatedEvent(
      titleBn: 'স্বাধীনতা ও জাতীয় দিবস',
      titleEn: 'Independence & National Day',
      descriptionBn: 'বাংলাদেশের মহান স্বাধীনতা ও জাতীয় দিবস।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2027, 3, 26),
      endDate: DateTime(2027, 3, 26),
      emoji: '🇧🇩',
    ),
    DatedEvent(
      titleBn: 'পহেলা বৈশাখ (বাংলা নববর্ষ)',
      titleEn: 'Pohela Boishakh',
      descriptionBn: 'বাংলা নববর্ষের প্রথম দিন, সারাদেশে বর্ষবরণ উৎসব।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2027, 4, 14),
      endDate: DateTime(2027, 4, 14),
      emoji: '🎉',
    ),
    DatedEvent(
      titleBn: 'মে দিবস',
      titleEn: 'May Day',
      descriptionBn: 'আন্তর্জাতিক শ্রমিক দিবস উপলক্ষে সরকারি ছুটি।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2027, 5, 1),
      endDate: DateTime(2027, 5, 1),
      emoji: '🛠️',
    ),
    DatedEvent(
      titleBn: 'ঈদ-উল-আযহা',
      titleEn: 'Eid-ul-Adha',
      descriptionBn: 'পবিত্র ঈদ-উল-আযহা উপলক্ষে ৬ দিনের সরকারি ছুটি।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2027, 5, 15),
      endDate: DateTime(2027, 5, 20),
      emoji: '🕌',
      isMoonDependent: true,
    ),
    DatedEvent(
      titleBn: 'বুদ্ধ পূর্ণিমা',
      titleEn: 'Buddha Purnima',
      descriptionBn: 'বৌদ্ধ ধর্মাবলম্বীদের প্রধান ধর্মীয় উৎসব।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2027, 5, 20),
      endDate: DateTime(2027, 5, 20),
      emoji: '🪷',
      isMoonDependent: true,
    ),
    DatedEvent(
      titleBn: 'পবিত্র আশুরা',
      titleEn: 'Ashura',
      descriptionBn: '১০ মহররম পবিত্র আশুরা উপলক্ষে সরকারি ছুটি।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2027, 6, 16),
      endDate: DateTime(2027, 6, 16),
      emoji: '🌙',
      isMoonDependent: true,
    ),
    DatedEvent(
      titleBn: 'জুলাই গণঅভ্যুত্থান দিবস',
      titleEn: 'July Mass Uprising Day',
      descriptionBn: '৫ আগস্ট জুলাই গণঅভ্যুত্থান স্মরণে সরকারি ছুটি।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2027, 8, 5),
      endDate: DateTime(2027, 8, 5),
      emoji: '🇧🇩',
    ),
    DatedEvent(
      titleBn: 'ঈদ-ই-মিলাদুন্নবী (সা.)',
      titleEn: 'Eid-e-Milad-un-Nabi',
      descriptionBn: 'পবিত্র ঈদ-ই-মিলাদুন্নবী (সা.) উপলক্ষে সরকারি ছুটি।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2027, 8, 15),
      endDate: DateTime(2027, 8, 15),
      emoji: '🕌',
      isMoonDependent: true,
    ),
    DatedEvent(
      titleBn: 'শুভ জন্মাষ্টমী',
      titleEn: 'Janmashtami',
      descriptionBn: 'শ্রীকৃষ্ণের জন্মাষ্টমী উপলক্ষে সরকারি ছুটি।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2027, 8, 25),
      endDate: DateTime(2027, 8, 25),
      emoji: '🪔',
      isMoonDependent: true,
    ),
    DatedEvent(
      titleBn: 'দুর্গাপূজা (নবমী ও বিজয়া দশমী)',
      titleEn: 'Durga Puja',
      descriptionBn: 'শারদীয় দুর্গাপূজার মহানবমী ও বিজয়া দশমী।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2027, 10, 9),
      endDate: DateTime(2027, 10, 10),
      emoji: '🌺',
      isMoonDependent: true,
    ),
    DatedEvent(
      titleBn: 'মহান বিজয় দিবস',
      titleEn: 'Victory Day',
      descriptionBn: '১৯৭১ সালের মহান মুক্তিযুদ্ধে বিজয়ের দিন।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2027, 12, 16),
      endDate: DateTime(2027, 12, 16),
      emoji: '🇧🇩',
    ),
    DatedEvent(
      titleBn: 'বড়দিন (যিশু খ্রিস্টের জন্মদিন)',
      titleEn: 'Christmas Day',
      descriptionBn: 'খ্রিস্টান ধর্মাবলম্বীদের প্রধান উৎসব বড়দিন।',
      category: EventCategory.govtHoliday,
      startDate: DateTime(2027, 12, 25),
      endDate: DateTime(2027, 12, 25),
      emoji: '🎄',
    ),
  ];

  // Official DSHE 2026 Secondary & Lower-Secondary School Holiday Blocks
  static final List<DatedEvent> _schoolHolidays = <DatedEvent>[
    DatedEvent(
      titleBn: 'রমজান ও ঈদ-উল-ফিতরের স্কুল ছুটি',
      titleEn: 'Ramadan & Eid-ul-Fitr School Vacation',
      descriptionBn:
          'মাউশি (DSHE) অনুমোদিত ১৯ দিনের পবিত্র রমজান, শব-ই-কদর ও ঈদ-উল-ফিতর ছুটি।',
      category: EventCategory.schoolHoliday,
      startDate: DateTime(2026, 3, 8),
      endDate: DateTime(2026, 3, 26),
      emoji: '🎒',
    ),
    DatedEvent(
      titleBn: 'গ্রীষ্মকালীন ও ঈদ-উল-আযহার স্কুল ছুটি',
      titleEn: 'Summer & Eid-ul-Adha School Vacation',
      descriptionBn:
          '১২ দিনের গ্রীষ্মকালীন অবকাশ ও ঈদ-উল-আযহার সমন্বিত বিদ্যালয় ছুটি।',
      category: EventCategory.schoolHoliday,
      startDate: DateTime(2026, 5, 24),
      endDate: DateTime(2026, 6, 4),
      emoji: '☀️',
    ),
    DatedEvent(
      titleBn: 'শীতকালীন ও বড়দিনের স্কুল ছুটি',
      titleEn: 'Winter & Christmas School Vacation',
      descriptionBn:
          'বার্ষিক পরীক্ষার পর ১০ দিনের শীতকালীন অবকাশ ও বড়দিনের ছুটি।',
      category: EventCategory.schoolHoliday,
      startDate: DateTime(2026, 12, 20),
      endDate: DateTime(2026, 12, 29),
      emoji: '🧣',
    ),
  ];

  /// Recurring cultural events in Bangladesh for a given Gregorian [year].
  static List<DatedEvent> culturalEventsForYear(int year) {
    return <DatedEvent>[
      DatedEvent(
        titleBn: 'সাকরাইন ও পৌষ সংক্রান্তি',
        titleEn: 'Shakrain Kite Festival',
        descriptionBn:
            'পৌষ মাসের শেষ দিনে পুরান ঢাকার ঐতিহ্যবাহী ঘুড়ি ওড়ানো, ফানুস ও পিঠা উৎসব।',
        category: EventCategory.cultural,
        startDate: DateTime(year, 1, 14),
        endDate: DateTime(year, 1, 15),
        emoji: '🪁',
      ),
      DatedEvent(
        titleBn: 'অমর একুশে বইমেলা',
        titleEn: 'Amar Ekushey Book Fair',
        descriptionBn:
            'বাংলা একাডেমি ও সোহরাওয়ার্দী উদ্যানে মাসব্যাপী প্রাণের বইমেলা।',
        category: EventCategory.cultural,
        startDate: DateTime(year, 2, 1),
        endDate: DateTime(year, 2, 28),
        emoji: '📚',
      ),
      DatedEvent(
        titleBn: 'পহেলা ফাল্গুন ও বসন্ত উৎসব',
        titleEn: 'Pohela Falgun',
        descriptionBn:
            'বাসন্তী রঙের পোশাক, ফুলের মালা ও গানে গানে ঋতুরাজ বসন্তকে বরণ।',
        category: EventCategory.cultural,
        startDate: DateTime(year, 2, 14),
        endDate: DateTime(year, 2, 14),
        emoji: '🌼',
      ),
      DatedEvent(
        titleBn: 'পহেলা বৈশাখ (মঙ্গল শোভাযাত্রা)',
        titleEn: 'Pohela Boishakh Celebration',
        descriptionBn:
            'ছায়ানটের প্রভাতি অনুষ্ঠান, মঙ্গল শোভাযাত্রা, হালখাতা ও পান্তা-ইলিশ।',
        category: EventCategory.cultural,
        startDate: DateTime(year, 4, 14),
        endDate: DateTime(year, 4, 14),
        emoji: '🎭',
      ),
      DatedEvent(
        titleBn: 'নবান্ন উৎসব (১ অগ্রহায়ণ)',
        titleEn: 'Nabanna Harvest Festival',
        descriptionBn:
            'নতুন আমন ধান ঘরে তোলার আনন্দ ও নবান্নের পিঠা-পায়েস উৎসব।',
        category: EventCategory.cultural,
        startDate: DateTime(year, 11, 16),
        endDate: DateTime(year, 11, 16),
        emoji: '🌾',
      ),
    ];
  }

  /// All seasonal windows covering Bangladeshi food, fruits, rice, and rain.
  static const List<SeasonalWindow> allSeasonalWindows = <SeasonalWindow>[
    // Food & Fruits
    SeasonalWindow(
      titleBn: 'ভাপা পিঠা, চিতই ও খেজুরের রস',
      subtitleBn: 'শীতের সবচেয়ে প্রিয় পিঠা-পুলির সময়',
      descriptionBn:
          'হিমেল সন্ধ্যায় মোড়ে মোড়ে আর ঘরে ঘরে ভাপা পিঠা, চিতই, পাটিসাপটা, দুধ পুলি এবং নতুন খেজুরের রস ও পাটালি গুড়ের মৌসুম।',
      category: EventCategory.food,
      emoji: '🥮',
      startMonth: 11,
      startDay: 16,
      endMonth: 2,
      endDay: 13,
      banglaMonthsLabel: 'অগ্রহায়ণ – মাঘ',
      details: <String>[
        'ভাপা পিঠা, চিতই ও সরিষা-শুঁটকি ভর্তা',
        'নতুন খেজুরের কাঁচা রস ও যশোরের পাটালি গুড়',
        'পৌষ সংক্রান্তি ও পিঠা মেলা',
      ],
    ),
    SeasonalWindow(
      titleBn: 'রাজশাহী ও চাঁপাইনবাবগঞ্জের আমের মৌসুম',
      subtitleBn: 'ফলের রাজা পাকা আম খাওয়ার সময়',
      descriptionBn:
          'মে মাসের মাঝামাঝি গুটি আম দিয়ে শুরু হয়ে জুলাই পর্যন্ত ধাপে ধাপে গোপালভোগ, হিমসাগর, ল্যাংড়া, আম্রপালি ও ফজলি আম পাকে।',
      category: EventCategory.food,
      emoji: '🥭',
      startMonth: 5,
      startDay: 15,
      endMonth: 7,
      endDay: 31,
      banglaMonthsLabel: 'জ্যৈষ্ঠ – শ্রাবণ',
      details: <String>[
        '১৫ মে: গুটি আম (মৌসুমের শুরু)',
        '২২ মে: গোপালভোগ • ২৫ মে: রানিপছন্দ ও লক্ষ্মণভোগ',
        '৩০ মে: হিমসাগর (ক্ষীরশাপাতি) — সেরা সুগন্ধি আম',
        '১০ জুন: ল্যাংড়া • ১৫ জুন: আম্রপালি ও ফজলি',
        '৫–১৫ জুলাই: বারি আম-৪, আশ্বিনা ও গৌরমতি',
      ],
    ),
    SeasonalWindow(
      titleBn: 'লিচু, কাঁঠাল ও জামের মধুমাস',
      subtitleBn: 'জ্যৈষ্ঠের মধুমাসের রসালো ফল',
      descriptionBn:
          'দিনাজপুর ও ঈশ্বরদীর টসটসে লিচু, মধুপুরের মিষ্টি কাঁঠাল আর কালো জামের সমারোহ।',
      category: EventCategory.food,
      emoji: '🍈',
      startMonth: 5,
      startDay: 10,
      endMonth: 7,
      endDay: 10,
      banglaMonthsLabel: 'বৈশাখ শেষ – আষাঢ়',
      details: <String>[
        'দিনাজপুরের চায়না-৩ ও বোম্বাই লিচু',
        'জাতীয় ফল কাঁঠাল ও কালো জাম',
      ],
    ),
    SeasonalWindow(
      titleBn: 'পদ্মা-মেঘনার ইলিশের ভরা মৌসুম',
      subtitleBn: 'বর্ষার রুপালি ইলিশ খাওয়ার সেরা সময়',
      descriptionBn:
          'ভরা বর্ষায় সাগর থেকে নদীতে ইলিশের ঝাঁক ওঠে। আগস্ট–সেপ্টেম্বর সবচেয়ে সুস্বাদু; অক্টোবরের মাঝামাঝি মা ইলিশ রক্ষায় ২২ দিনের নিষেধাজ্ঞা থাকে।',
      category: EventCategory.food,
      emoji: '🐟',
      startMonth: 7,
      startDay: 1,
      endMonth: 10,
      endDay: 15,
      banglaMonthsLabel: 'আষাঢ় – আশ্বিন',
      details: <String>[
        'আগস্ট ও সেপ্টেম্বর: সবচেয়ে বেশি ও সুস্বাদু ইলিশ',
        'অক্টোবর মাঝামাঝি: প্রজনন মৌসুমে সরকারি নিষেধাজ্ঞা',
      ],
    ),
    SeasonalWindow(
      titleBn: 'ভাদ্রের পাকা তাল ও তালের পিঠা',
      subtitleBn: 'তালের বড়া ও তালের রুটির মৌসুম',
      descriptionBn:
          'ভাদ্র মাসের তালপাকা গরমে পাকা তালের রস দিয়ে তালের বড়া, পিঠা ও ক্ষীর তৈরি হয়।',
      category: EventCategory.food,
      emoji: '🌴',
      startMonth: 8,
      startDay: 15,
      endMonth: 9,
      endDay: 30,
      banglaMonthsLabel: 'ভাদ্র – আশ্বিন',
    ),

    // Rice & Agriculture
    SeasonalWindow(
      titleBn: 'আমন ধান কাটা ও ঘরে তোলা',
      subtitleBn: 'সোনালি ধানের মাঠ ও নবান্ন',
      descriptionBn:
          'মাঠজুড়ে পাকা সোনালি আমন ধান কাটা, মাড়াই এবং নতুন চালের পিঠা-পায়েসের ধুম।',
      category: EventCategory.agriculture,
      emoji: '🌾',
      startMonth: 11,
      startDay: 15,
      endMonth: 1,
      endDay: 15,
      banglaMonthsLabel: 'অগ্রহায়ণ – পৌষ',
    ),
    SeasonalWindow(
      titleBn: 'বোরো ধানের চারা রোপণ',
      subtitleBn: 'শীতের সেচনির্ভর বোরো চাষের শুরু',
      descriptionBn:
          'দেশের সর্বোচ্চ ফলনশীল বোরো ধানের বীজতলা তৈরি ও জমিতে চারা রোপণের সময়।',
      category: EventCategory.agriculture,
      emoji: '🌱',
      startMonth: 11,
      startDay: 15,
      endMonth: 2,
      endDay: 15,
      banglaMonthsLabel: 'অগ্রহায়ণ – ফাল্গুন',
    ),
    SeasonalWindow(
      titleBn: 'আউশ ধান বপন ও রোপণ',
      subtitleBn: 'গ্রীষ্মের প্রাক-মৌসুমি ধান চাষ',
      descriptionBn:
          'চৈত্র-বৈশাখের বৃষ্টি শুরু হলে বৃষ্টিনির্ভর আউশ ধান বপন ও রোপণ করা হয়।',
      category: EventCategory.agriculture,
      emoji: '🌱',
      startMonth: 3,
      startDay: 15,
      endMonth: 4,
      endDay: 30,
      banglaMonthsLabel: 'চৈত্র – বৈশাখ',
    ),
    SeasonalWindow(
      titleBn: 'বোরো ধান কাটা (হাওর ও সমতল)',
      subtitleBn: 'সারা দেশের সবচেয়ে বড় ধান সংগ্রহ',
      descriptionBn:
          'বৈশাখের শুরুতে হাওরাঞ্চল থেকে শুরু হয়ে জ্যৈষ্ঠ পর্যন্ত পুরো দেশে বোরো ধান কাটা হয়।',
      category: EventCategory.agriculture,
      emoji: '🚜',
      startMonth: 4,
      startDay: 15,
      endMonth: 6,
      endDay: 15,
      banglaMonthsLabel: 'বৈশাখ – জ্যৈষ্ঠ',
    ),
    SeasonalWindow(
      titleBn: 'আমন ধানের চারা রোপণ',
      subtitleBn: 'বর্ষার বৃষ্টিনির্ভর প্রধান আমন চাষ',
      descriptionBn:
          'আষাঢ়-শ্রাবণের বৃষ্টির পানিতে দেশের সবচেয়ে বড় এলাকাজুড়ে আমন ধানের চারা রোপণ করা হয়।',
      category: EventCategory.agriculture,
      emoji: '🌿',
      startMonth: 6,
      startDay: 20,
      endMonth: 8,
      endDay: 31,
      banglaMonthsLabel: 'আষাঢ় – ভাদ্র',
    ),
    SeasonalWindow(
      titleBn: 'আউশ ধান কাটা',
      subtitleBn: 'বর্ষার শেষে আউশ ফসল সংগ্রহ',
      descriptionBn:
          'শ্রাবণ ও ভাদ্র মাসে পাকা আউশ ধান কেটে ঘরে তোলা হয়।',
      category: EventCategory.agriculture,
      emoji: '🌾',
      startMonth: 7,
      startDay: 1,
      endMonth: 8,
      endDay: 31,
      banglaMonthsLabel: 'আষাঢ় – ভাদ্র',
    ),

    // Rain & Weather
    SeasonalWindow(
      titleBn: 'কালবৈশাখী ও প্রাক-বর্ষা বৃষ্টি',
      subtitleBn: 'বিকেলের ঝোড়ো হাওয়া ও স্বস্তির বৃষ্টি',
      descriptionBn:
          'চৈত্রের খরা কাটিয়ে বৈশাখ-জ্যৈষ্ঠে বিকেলবেলা মেঘ গর্জনসহ কালবৈশাখী ঝড় ও বৃষ্টি নামে।',
      category: EventCategory.weather,
      emoji: '⛈️',
      startMonth: 4,
      startDay: 1,
      endMonth: 5,
      endDay: 31,
      banglaMonthsLabel: 'চৈত্র শেষ – জ্যৈষ্ঠ',
    ),
    SeasonalWindow(
      titleBn: 'বর্ষাকাল — মৌসুমি বৃষ্টির শুরু ও ভরা বর্ষা',
      subtitleBn: 'জুনের প্রথমার্ধে বর্ষার আগমন, আষাঢ়-শ্রাবণে অবিরাম বৃষ্টি',
      descriptionBn:
          'জুনের শুরু থেকে দ্বিতীয় সপ্তাহের মধ্যে বাংলাদেশে দক্ষিণ-পশ্চিম মৌসুমি বায়ু প্রবেশ করে। আষাঢ় ও শ্রাবণ সবচেয়ে বৃষ্টিবহুল মাস—কদম ও কেয়া ফুলের সময়।',
      category: EventCategory.weather,
      emoji: '🌧️',
      startMonth: 6,
      startDay: 10,
      endMonth: 9,
      endDay: 25,
      banglaMonthsLabel: 'জ্যৈষ্ঠ শেষ – আশ্বিন',
      details: <String>[
        'মৌসুমি বৃষ্টির শুরু: সাধারণত ১০–১৫ জুন (জ্যৈষ্ঠ শেষ)',
        'সর্বোচ্চ বৃষ্টিপাত: জুলাই–আগস্ট (আষাঢ়–শ্রাবণ)',
      ],
    ),
    SeasonalWindow(
      titleBn: 'শরতের কাশফুল ও শুভ্র মেঘ',
      subtitleBn: 'নদীর পাড়ে কাশফুল আর শিউলি ভোর',
      descriptionBn:
          'বর্ষা শেষে নীল আকাশে সাদা মেঘের ভেলা, নদীতীরে কাশফুল এবং সকালে শিউলি ফুলের সুবাস।',
      category: EventCategory.weather,
      emoji: '☁️',
      startMonth: 9,
      startDay: 16,
      endMonth: 10,
      endDay: 16,
      banglaMonthsLabel: 'ভাদ্র শেষ – আশ্বিন',
    ),
    SeasonalWindow(
      titleBn: 'শীতের কুয়াশা ও অতিথি পাখি',
      subtitleBn: 'হিমেল সকাল আর মিষ্টি রোদ',
      descriptionBn:
          'ভোরের ঘন কুয়াশা, শিশিরভেজা ঘাস এবং হাওর ও জাহাঙ্গীরনগর বিশ্ববিদ্যালয়ে অতিথি পাখির আগমন।',
      category: EventCategory.weather,
      emoji: '🌫️',
      startMonth: 12,
      startDay: 1,
      endMonth: 2,
      endDay: 10,
      banglaMonthsLabel: 'অগ্রহায়ণ – মাঘ',
    ),
    SeasonalWindow(
      titleBn: 'বসন্তের দক্ষিণা হাওয়া',
      subtitleBn: 'পলাশ-শিমুল আর কোকিলের ডাক',
      descriptionBn:
          'শীতের বিদায় ও নাতিশীতোষ্ণ মনোরম আবহাওয়া—গাছে গাছে নতুন পাতা আর পলাশ-শিমুলের রঙ।',
      category: EventCategory.weather,
      emoji: '🌸',
      startMonth: 2,
      startDay: 14,
      endMonth: 4,
      endDay: 13,
      banglaMonthsLabel: 'ফাল্গুন – চৈত্র',
    ),
  ];

  /// All dated events (govt holidays + school holidays + cultural events) for [year].
  static List<DatedEvent> eventsForYear(int year) {
    final all = <DatedEvent>[
      ..._fixedGovtHolidays.where(
        (e) => e.startDate.year == year || e.endDate.year == year,
      ),
      ..._schoolHolidays.where(
        (e) => e.startDate.year == year || e.endDate.year == year,
      ),
      ...culturalEventsForYear(year),
    ];
    all.sort((a, b) => a.startDate.compareTo(b.startDate));
    return all;
  }

  static List<DatedEvent> govtHolidaysForYear(int year) {
    return _fixedGovtHolidays
        .where((e) => e.startDate.year == year || e.endDate.year == year)
        .toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
  }

  static List<DatedEvent> get allSchoolHolidays =>
      List<DatedEvent>.unmodifiable(_schoolHolidays);

  /// All dated events occurring on [date].
  static List<DatedEvent> eventsOn(DateTime date) {
    final candidateYears = <int>{date.year};
    final results = <DatedEvent>[];
    for (final y in candidateYears) {
      for (final e in eventsForYear(y)) {
        if (e.occursOn(date)) {
          results.add(e);
        }
      }
    }
    return results;
  }

  /// All seasonal windows (food, rice, weather) active on [date].
  static List<SeasonalWindow> activeSeasonsOn(DateTime date) {
    return allSeasonalWindows.where((w) => w.isActiveOn(date)).toList();
  }

  /// Next [limit] upcoming dated events starting on or after [from].
  static List<DatedEvent> upcomingEvents(DateTime from, {int limit = 5}) {
    final day = DateTime(from.year, from.month, from.day);
    final combined = <DatedEvent>[
      ...eventsForYear(day.year),
      ...eventsForYear(day.year + 1),
    ];
    final upcoming = combined
        .where((e) {
          final end = DateTime(e.endDate.year, e.endDate.month, e.endDate.day);
          return !end.isBefore(day);
        })
        .toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));

    if (upcoming.length <= limit) return upcoming;
    return upcoming.sublist(0, limit);
  }
}
