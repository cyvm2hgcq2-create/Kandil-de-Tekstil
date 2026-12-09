import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AppTheme {
  // Birebir Doğal 3 Renk Paleti (Siyah, Mavi, Beyaz)
  static const Color naturalBlack = Color(0xFF121212); // Doğal Siyah (#121212)
  static const Color naturalBlue = Color(0xFF1E3A8A);  // Doğal Mavi (#1E3A8A)
  static const Color pureWhite = Color(0xFFFFFFFF);    // Saf Beyaz (#FFFFFF)
  static const Color waterBlue = Color(0xFFF4F6F8);    // Sırıtmayan, Şık ve Yumuşak Nötr Ton (#F4F6F8)

  // Aliases for compatibility
  static const Color primaryIndigo = naturalBlue;
  static const Color primaryOrange = naturalBlue;
  static const Color mediumGrey = naturalBlue;
  static const Color deepBlack = naturalBlack;
  static const Color color4A5C6A = naturalBlue;
  static const Color colorCCD0CF = pureWhite;
  static const Color color9BA8AB = naturalBlue;
  static const Color color06141B = pureWhite;

  // UI Mappings for 3 Colors Only:
  static Color cardBg(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF1E1E20)
        : pureWhite;
  }

  static Color scaffoldBg(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF121212)
        : const Color(0xFFF8F9FA);
  }

  static Color textMain(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFF3F4F6)
        : naturalBlack;
  }

  static Color textMuted(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF9CA3AF)
        : naturalBlue;
  }

  static Color separator(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF2C2C2E)
        : const Color(0xFFE5E7EB);
  }

  static Color columnBg(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF1C1C1E)
        : const Color(0xFFF0F4F8);
  }

  static Color fill(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF2C2C2E)
        : const Color(0xFFF3F4F6);
  }

  // Apple Design System Light Theme
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF8F9FA),
      primaryColor: naturalBlue,
      colorScheme: ColorScheme.light(
        primary: naturalBlue,
        secondary: naturalBlue,
        surface: pureWhite,
        onSurface: naturalBlack,
      ),
      fontFamily: '.SF Pro Text',
      textTheme: const TextTheme(
        bodyLarge: TextStyle(fontFamily: '.SF Pro Text', letterSpacing: -0.2),
        bodyMedium: TextStyle(fontFamily: '.SF Pro Text', letterSpacing: -0.2),
      ),
    );
  }

  // Apple Design System Dark Theme
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF121212),
      primaryColor: naturalBlue,
      colorScheme: ColorScheme.dark(
        primary: naturalBlue,
        secondary: naturalBlue,
        surface: const Color(0xFF1E1E20),
        onSurface: const Color(0xFFF3F4F6),
      ),
      fontFamily: '.SF Pro Text',
      textTheme: const TextTheme(
        bodyLarge: TextStyle(fontFamily: '.SF Pro Text', letterSpacing: -0.2),
        bodyMedium: TextStyle(fontFamily: '.SF Pro Text', letterSpacing: -0.2),
      ),
    );
  }

  // Cupertino Theme Data (iOS Native Look)
  static CupertinoThemeData get cupertinoTheme {
    return const CupertinoThemeData(
      brightness: Brightness.light,
      primaryColor: naturalBlue,
      scaffoldBackgroundColor: Color(0xFFF8F9FA),
      barBackgroundColor: pureWhite,
      textTheme: CupertinoTextThemeData(
        textStyle: TextStyle(
          fontFamily: '.SF Pro Text',
          color: naturalBlack,
          letterSpacing: -0.2,
        ),
      ),
    );
  }
}
