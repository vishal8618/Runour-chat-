import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const black = Color(0xFF050506);
  static const white = Color(0xFFF6F7F9);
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

extension AppThemeColors on BuildContext {
  bool get isRumourLight => Theme.of(this).brightness == Brightness.light;

  Color get appBackground =>
      isRumourLight ? AppColors.white : AppColors.black;

  Color get appSurface =>
      isRumourLight ? const Color(0xFFECEEF2) : AppColors.surface;

  Color get appPanel =>
      isRumourLight ? Colors.white : AppColors.panel;

  Color get appLine =>
      isRumourLight ? const Color(0xFFD8DCE3) : AppColors.line;

  Color get appText =>
      isRumourLight ? const Color(0xFF111317) : AppColors.text;

  Color get appMuted =>
      isRumourLight ? const Color(0xFF6D7380) : AppColors.muted;

  Color get appBubble =>
      isRumourLight ? const Color(0xFFFFFFFF) : AppColors.bubble;

  Color get appBubbleMine => AppColors.bubbleMine;

  Color get appBackButton =>
      isRumourLight ? const Color(0xFFE1E7F0) : const Color(0xFF1E2938);
}

class AppTheme {
  static ThemeData dark() {
    return _build(
      brightness: Brightness.dark,
      background: AppColors.black,
      surface: AppColors.surface,
      panel: AppColors.panel,
      line: AppColors.line,
      text: AppColors.text,
      muted: AppColors.muted,
    );
  }

  static ThemeData light() {
    return _build(
      brightness: Brightness.light,
      background: AppColors.white,
      surface: const Color(0xFFECEEF2),
      panel: Colors.white,
      line: const Color(0xFFD8DCE3),
      text: const Color(0xFF111317),
      muted: const Color(0xFF6D7380),
    );
  }

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color panel,
    required Color line,
    required Color text,
    required Color muted,
  }) {
    final textTheme = TextTheme(
      headlineLarge: GoogleFonts.inter(
        fontSize: 34,
        height: 0.98,
        fontWeight: FontWeight.w800,
        color: text,
      ),
      headlineMedium: GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: text,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: text,
      ),
      bodyLarge: GoogleFonts.inter(fontSize: 16, color: text),
      bodyMedium: GoogleFonts.inter(fontSize: 14, color: text),
      bodySmall: GoogleFonts.inter(fontSize: 12, color: muted),
    );

    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: background,
      fontFamily: GoogleFonts.inter().fontFamily,
      colorScheme: ColorScheme.fromSeed(
        brightness: brightness,
        primary: AppColors.lime,
        seedColor: AppColors.lime,
        surface: surface,
        onSurface: text,
      ),
      textTheme: textTheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: panel,
        hintStyle: GoogleFonts.inter(color: muted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: line),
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
