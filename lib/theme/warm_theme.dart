import 'package:bangla_date/data/bangladesh_data.dart';
import 'package:flutter/material.dart';

/// Warm, Bangladesh-inspired color system for both Light and Dark modes.
class WarmColors extends ThemeExtension<WarmColors> {
  const WarmColors({
    required this.cardBorder,
    required this.mutedText,
    required this.heroStart,
    required this.heroEnd,
    required this.pillBackground,
    required this.weekendText,
    required this.govtHolidayAccent,
    required this.schoolHolidayAccent,
    required this.culturalAccent,
    required this.foodAccent,
    required this.agricultureAccent,
    required this.weatherAccent,
  });

  final Color cardBorder;
  final Color mutedText;
  final Color heroStart;
  final Color heroEnd;
  final Color pillBackground;
  final Color weekendText;
  final Color govtHolidayAccent;
  final Color schoolHolidayAccent;
  final Color culturalAccent;
  final Color foodAccent;
  final Color agricultureAccent;
  final Color weatherAccent;

  Color accentForCategory(EventCategory category) {
    switch (category) {
      case EventCategory.govtHoliday:
        return govtHolidayAccent;
      case EventCategory.schoolHoliday:
        return schoolHolidayAccent;
      case EventCategory.cultural:
        return culturalAccent;
      case EventCategory.food:
        return foodAccent;
      case EventCategory.agriculture:
        return agricultureAccent;
      case EventCategory.weather:
        return weatherAccent;
    }
  }

  static const WarmColors light = WarmColors(
    cardBorder: Color(0xFFECE0CE),
    mutedText: Color(0xFF6E5A4B),
    heroStart: Color(0xFFFFF4E3),
    heroEnd: Color(0xFFFDE6D2),
    pillBackground: Color(0xFFF3E7D6),
    weekendText: Color(0xFFB84A27),
    govtHolidayAccent: Color(0xFFB84A27),
    schoolHolidayAccent: Color(0xFF2D6A4F),
    culturalAccent: Color(0xFFD98A1C),
    foodAccent: Color(0xFFC86428),
    agricultureAccent: Color(0xFF3E7B48),
    weatherAccent: Color(0xFF2B6F8E),
  );

  static const WarmColors dark = WarmColors(
    cardBorder: Color(0xFF362B22),
    mutedText: Color(0xFFB5A495),
    heroStart: Color(0xFF2A1F17),
    heroEnd: Color(0xFF231914),
    pillBackground: Color(0xFF32271E),
    weekendText: Color(0xFFE07A5F),
    govtHolidayAccent: Color(0xFFE07A5F),
    schoolHolidayAccent: Color(0xFF52B788),
    culturalAccent: Color(0xFFF2B84B),
    foodAccent: Color(0xFFE58F4B),
    agricultureAccent: Color(0xFF6BBF73),
    weatherAccent: Color(0xFF5FA8D3),
  );

  @override
  WarmColors copyWith({
    Color? cardBorder,
    Color? mutedText,
    Color? heroStart,
    Color? heroEnd,
    Color? pillBackground,
    Color? weekendText,
    Color? govtHolidayAccent,
    Color? schoolHolidayAccent,
    Color? culturalAccent,
    Color? foodAccent,
    Color? agricultureAccent,
    Color? weatherAccent,
  }) {
    return WarmColors(
      cardBorder: cardBorder ?? this.cardBorder,
      mutedText: mutedText ?? this.mutedText,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
      pillBackground: pillBackground ?? this.pillBackground,
      weekendText: weekendText ?? this.weekendText,
      govtHolidayAccent: govtHolidayAccent ?? this.govtHolidayAccent,
      schoolHolidayAccent: schoolHolidayAccent ?? this.schoolHolidayAccent,
      culturalAccent: culturalAccent ?? this.culturalAccent,
      foodAccent: foodAccent ?? this.foodAccent,
      agricultureAccent: agricultureAccent ?? this.agricultureAccent,
      weatherAccent: weatherAccent ?? this.weatherAccent,
    );
  }

  @override
  WarmColors lerp(ThemeExtension<WarmColors>? other, double t) {
    if (other is! WarmColors) return this;
    return WarmColors(
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
      pillBackground: Color.lerp(pillBackground, other.pillBackground, t)!,
      weekendText: Color.lerp(weekendText, other.weekendText, t)!,
      govtHolidayAccent:
          Color.lerp(govtHolidayAccent, other.govtHolidayAccent, t)!,
      schoolHolidayAccent:
          Color.lerp(schoolHolidayAccent, other.schoolHolidayAccent, t)!,
      culturalAccent: Color.lerp(culturalAccent, other.culturalAccent, t)!,
      foodAccent: Color.lerp(foodAccent, other.foodAccent, t)!,
      agricultureAccent:
          Color.lerp(agricultureAccent, other.agricultureAccent, t)!,
      weatherAccent: Color.lerp(weatherAccent, other.weatherAccent, t)!,
    );
  }
}

class WarmTheme {
  WarmTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFFBF6EE),
        colorScheme: const ColorScheme.light(
          surface: Color(0xFFFFFDF9),
          onSurface: Color(0xFF261C15),
          primary: Color(0xFFB84A27),
          onPrimary: Color(0xFFFFFDF9),
          secondary: Color(0xFF2D6A4F),
          onSecondary: Color(0xFFFFFDF9),
          tertiary: Color(0xFFD98A1C),
          error: Color(0xFFB00020),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFFFFFDF9),
          indicatorColor: const Color(0xFFB84A27).withValues(alpha: 0.14),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected
                  ? const Color(0xFFB84A27)
                  : const Color(0xFF6E5A4B),
            );
          }),
        ),
        extensions: const <ThemeExtension<dynamic>>[WarmColors.light],
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF16120E),
        colorScheme: const ColorScheme.dark(
          surface: Color(0xFF221B15),
          onSurface: Color(0xFFF6EFE6),
          primary: Color(0xFFE07A5F),
          onPrimary: Color(0xFF16120E),
          secondary: Color(0xFF52B788),
          onSecondary: Color(0xFF16120E),
          tertiary: Color(0xFFF2B84B),
          error: Color(0xFFCF6679),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF1E1712),
          indicatorColor: const Color(0xFFE07A5F).withValues(alpha: 0.2),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected
                  ? const Color(0xFFE07A5F)
                  : const Color(0xFFB5A495),
            );
          }),
        ),
        extensions: const <ThemeExtension<dynamic>>[WarmColors.dark],
      );
}
