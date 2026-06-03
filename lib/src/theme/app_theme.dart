import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const black = Color(0xFF050506);
  static const surface = Color(0xFF0B0C10);
  static const panel = Color(0xFF101218);
  static const line = Color(0xFF242730);
  static const muted = Color(0xFF8D93A1);
  static const text = Color(0xFFF6F7F9);
  static const lime = Color(0xFFB8FF45);
  static const identityGradientStart = Color(0xFFFFE83A);
  static const identityGradientEnd = Color(0xFF9BE72A);
  static const bubble = Color(0xFF141821);
  static const bubbleMine = Color(0xFFB8FF45);
}

class AppTheme {
  static ThemeData dark() {
    final textTheme = TextTheme(
      headlineLarge: GoogleFonts.inter(
        fontSize: 34,
        height: 0.98,
        fontWeight: FontWeight.w800,
        color: AppColors.text,
      ),
      headlineMedium: GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: AppColors.text,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
      ),
      bodyLarge: GoogleFonts.inter(fontSize: 16, color: AppColors.text),
      bodyMedium: GoogleFonts.inter(fontSize: 14, color: AppColors.text),
      bodySmall: GoogleFonts.inter(fontSize: 12, color: AppColors.muted),
    );

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.black,
      fontFamily: GoogleFonts.inter().fontFamily,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.lime,
        surface: AppColors.surface,
        onSurface: AppColors.text,
      ),
      textTheme: textTheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.panel,
        hintStyle: GoogleFonts.inter(color: AppColors.muted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.lime, width: 1.4),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.lime,
          foregroundColor: Colors.black,
          minimumSize: const Size.fromHeight(54),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
