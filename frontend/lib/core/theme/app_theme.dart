import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Core Palette (Hyper-Modern) ───────────────────────────────────────────
  static const Color background = Color(
    0xFFF4F4F9,
  ); // Slightly cooler off-white
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFEFEFF6);

  // High-Energy Accents
  static const Color accent = Color(0xFFFF3366); // Cyber Pink/Coral
  static const Color accentAlt = Color(0xFFFF9933); // Neon Orange
  static const Color secondary = Color(0xFF00E676); // Toxic Green (Success)
  static const Color highlight = Color(0xFF7C3AED); // Y2K Purple
  static const Color highlightAlt = Color(0xFF00F0FF); // Liquid Cyan

  // Text
  static const Color textPrimary = Color(0xFF0F0F13); // Almost black, blue tint
  static const Color textSecondary = Color(0xFF6B6B7B);
  static const Color textMuted = Color(0xFFA0A0B0);

  // Semantic
  static const Color error = Color(0xFFFF2A5F);
  static const Color success = Color(0xFF00E676);
  static const Color warning = Color(0xFFFFD600);

  // Glass / Bento styling
  static const Color glassBg = Color(0xB3FFFFFF); // 70% white
  static const Color glassBorder = Color(0x4DFFFFFF); // Glossy inner stroke
  static const double bentoRadius = 32.0; // Extreme roundness

  // ── Gradients ───────────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [accent, highlight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient energeticGradient = LinearGradient(
    colors: [accent, accentAlt],
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
  );

  static const LinearGradient liquidGradient = LinearGradient(
    colors: [highlight, highlightAlt],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Shadows (Deep & Juicy) ──────────────────────────────────────────────────
  static List<BoxShadow> get bentoShadow => [
    const BoxShadow(
      color: Color(0x0A000000), // Very soft, wide shadow
      blurRadius: 40,
      offset: Offset(0, 16),
    ),
    const BoxShadow(
      color: Color(0x05000000), // Sharp contact shadow
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get hoverGlow => [
    BoxShadow(
      color: highlight.withValues(alpha: 0.3),
      blurRadius: 30,
      spreadRadius: -5,
      offset: const Offset(0, 10),
    ),
  ];

  // ── ThemeData ────────────────────────────────────────────────────────────────
  static ThemeData get lightTheme {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme();

    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: background,
      primaryColor: accent,
      colorScheme: const ColorScheme.light(
        primary: accent,
        secondary: highlight,
        surface: surface,
        error: error,
        onPrimary: Colors.white,
        onSurface: textPrimary,
      ),
      fontFamilyFallback: const ['NotoColorEmoji'],

      // ── Text Theme (Heavier & Tighter for GenZ Vibe)
      textTheme: baseTextTheme
          .apply(fontFamilyFallback: ['NotoColorEmoji'])
          .copyWith(
            displayLarge: GoogleFonts.plusJakartaSans(
              textStyle: const TextStyle(fontFamilyFallback: ['NotoColorEmoji']),
              color: textPrimary,
              fontWeight: FontWeight.w900, // Black weight
              fontSize: 44,
              letterSpacing: -2.0,
              height: 1.1,
            ),
            displayMedium: GoogleFonts.plusJakartaSans(
              textStyle: const TextStyle(fontFamilyFallback: ['NotoColorEmoji']),
              color: textPrimary,
              fontWeight: FontWeight.w900,
              fontSize: 34,
              letterSpacing: -1.5,
              height: 1.1,
            ),
            headlineLarge: GoogleFonts.plusJakartaSans(
              textStyle: const TextStyle(fontFamilyFallback: ['NotoColorEmoji']),
              color: textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 28,
              letterSpacing: -1.0,
            ),
            headlineMedium: GoogleFonts.plusJakartaSans(
              textStyle: const TextStyle(fontFamilyFallback: ['NotoColorEmoji']),
              color: textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 24,
              letterSpacing: -0.5,
            ),
            titleLarge: GoogleFonts.plusJakartaSans(
              textStyle: const TextStyle(fontFamilyFallback: ['NotoColorEmoji']),
              color: textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 18,
              letterSpacing: -0.3,
            ),
            bodyLarge: GoogleFonts.inter(
              textStyle: const TextStyle(fontFamilyFallback: ['NotoColorEmoji']),
              color: textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.2,
            ),
            bodyMedium: GoogleFonts.inter(
              textStyle: const TextStyle(fontFamilyFallback: ['NotoColorEmoji']),
              color: textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            bodySmall: GoogleFonts.inter(
              textStyle: const TextStyle(fontFamilyFallback: ['NotoColorEmoji']),
              color: textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            labelLarge: GoogleFonts.plusJakartaSans(
              textStyle: const TextStyle(fontFamilyFallback: ['NotoColorEmoji']),
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 16,
              letterSpacing: 0,
            ),
          ),

      // ── Input Decoration (Chunky & Soft)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.6),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 20,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: Color(0x33000000), width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(
            color: Colors.white,
            width: 2.0,
          ), // Glossy
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: highlight, width: 2.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: error, width: 2.0),
        ),
        labelStyle: GoogleFonts.inter(
          color: textSecondary,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: GoogleFonts.inter(
          color: textMuted,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
