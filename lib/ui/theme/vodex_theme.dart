import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class VodexColors {
  VodexColors._();

  static const Color background = Color(0xFF08141A);
  static const Color surface = Color(0xFF10232B);
  static const Color card = Color(0xFF18313A);
  static const Color accent = Color(0xFF28C7B7);
  static const Color rating = Color(0xFFF59E0B);
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFFA3B8BE);
  static const Color border = Color(0xFF29434B);
}

class VodexTheme {
  VodexTheme._();

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
      bodyColor: VodexColors.textPrimary,
      displayColor: VodexColors.textPrimary,
    );

    return base.copyWith(
      scaffoldBackgroundColor: VodexColors.background,
      colorScheme: const ColorScheme.dark(
        primary: VodexColors.accent,
        secondary: VodexColors.rating,
        surface: VodexColors.surface,
        onPrimary: Colors.white,
        onSecondary: Colors.black,
        onSurface: VodexColors.textPrimary,
      ),
      cardColor: VodexColors.card,
      dividerColor: VodexColors.border,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: VodexColors.background,
        foregroundColor: VodexColors.textPrimary,
        elevation: 0,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: VodexColors.textPrimary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: VodexColors.surface,
        hintStyle: const TextStyle(color: VodexColors.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: VodexColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: VodexColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: VodexColors.accent, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: VodexColors.accent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),
    );
  }
}
