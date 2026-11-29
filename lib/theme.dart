import 'package:flutter/material.dart';

/// SUPER AI GODFATHER — premium dark theme:
/// black, dark grey, electric blue, purple.
class GodfatherTheme {
  static const Color black = Color(0xFF0A0A0F);
  static const Color darkGrey = Color(0xFF1A1A24);
  static const Color cardGrey = Color(0xFF23232F);
  static const Color electricBlue = Color(0xFF2E7DFF);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color textPrimary = Color(0xFFF2F2F7);
  static const Color textMuted = Color(0xFF9CA3AF);

  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: black,
        primaryColor: electricBlue,
        colorScheme: const ColorScheme.dark(
          primary: electricBlue,
          secondary: purple,
          surface: cardGrey,
          background: black,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: black,
          foregroundColor: textPrimary,
          elevation: 0,
        ),
        cardTheme: CardTheme(
          color: cardGrey,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: electricBlue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: darkGrey,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: textPrimary),
          bodySmall: TextStyle(color: textMuted),
        ),
      );
}
