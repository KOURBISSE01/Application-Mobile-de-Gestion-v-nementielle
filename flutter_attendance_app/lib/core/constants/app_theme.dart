import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryGreen  = Color(0xFF006747);
  static const Color lightGreen    = Color(0xFF00855C);
  static const Color accentGreen   = Color(0xFF4CAF82);
  static const Color white         = Color(0xFFFFFFFF);
  static const Color background    = Color(0xFFF5F7F5);
  static const Color cardWhite     = Color(0xFFFFFFFF);
  static const Color textDark      = Color(0xFF1A2E25);
  static const Color textGrey      = Color(0xFF7A8C84);
  static const Color divider       = Color(0xFFE8EDE9);
  static const Color errorRed      = Color(0xFFE53935);
  static const Color successGreen  = Color(0xFF43A047);

  // Pour compatibilité avec l'ancien code
  static const Color primaryColor   = primaryGreen;
  static const Color secondaryColor = lightGreen;
  static const Color accentColor    = errorRed;
  static const Color darkBg         = Color(0xFF1A2E25);
  static const Color cardDark       = Color(0xFF1A2E25);
  static const Color surfaceDark    = Color(0xFF1A2E25);
  static const Color textPrimary    = textDark;
  static const Color textSecondary  = textGrey;

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryGreen, lightGreen],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient headerGradient = LinearGradient(
    colors: [Color(0xFF004D35), primaryGreen],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [lightGreen, successGreen],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient dangerGradient = LinearGradient(
    colors: [errorRed, Color(0xFFEF4444)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.light(
        primary: primaryGreen,
        secondary: lightGreen,
        surface: cardWhite,
        error: errorRed,
        onPrimary: white,
        onSurface: textDark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: white),
        titleTextStyle: TextStyle(
          color: white, fontSize: 18, fontWeight: FontWeight.w700),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
            fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.5),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: divider, width: 1.5)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: divider, width: 1.5)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryGreen, width: 2)),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: errorRed, width: 1.5)),
        labelStyle: const TextStyle(color: textGrey, fontSize: 14),
        hintStyle: const TextStyle(color: textGrey, fontSize: 14),
        prefixIconColor: primaryGreen,
      ),
      cardTheme: CardThemeData(
        color: cardWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: divider, width: 1)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: textDark,
        contentTextStyle: const TextStyle(color: white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: textDark, fontSize: 28, fontWeight: FontWeight.w800),
        displayMedium: TextStyle(color: textDark, fontSize: 22, fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(color: textDark, fontSize: 16),
        bodyMedium: TextStyle(color: textGrey, fontSize: 14),
        labelLarge: TextStyle(color: white, fontSize: 16, fontWeight: FontWeight.w700),
      ),
    );
  }

  static ThemeData get darkTheme => lightTheme;
}