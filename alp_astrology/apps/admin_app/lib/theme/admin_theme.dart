import 'package:flutter/material.dart';

abstract final class AdminTheme {
  // Clean, Executive Light Canvas & Modern Surfaces
  static const Color background = Color(0xFFF8FAFC); // Crisp slate-50 canvas
  static const Color surface = Color(0xFFFFFFFF); // Pure white header & surfaces
  static const Color surfaceElevated = Color(0xFFF1F5F9); // Slate-100 containers/inputs
  static const Color surfaceCard = Color(0xFFFFFFFF); // Pure white cards with clean borders
  static const Color surfaceCardBorder = Color(0xFFE2E8F0); // Modern subtle slate-200 border
  static const Color surfaceGlass = Color(0x08000000);

  // 24K Vedic Celestial Gold (Warm, readable & executive on light bg)
  static const Color gold = Color(0xFFD97706); // Amber-600
  static const Color goldLight = Color(0xFFB45309); // Amber-700 (high contrast for text on white)
  static const Color goldDark = Color(0xFF92400E); // Deep amber
  static const Color goldGlow = Color(0x29D97706);

  // Subtle ("Shuttle") Elegant Royal Amethyst (Training Academy 90D)
  // Replaced the eye-piercing neon purple (#8B5CF6 / #A78BFA) with a soft, muted, executive slate-violet
  static const Color purple = Color(0xFF6B5B95); // Subtle, muted royal amethyst
  static const Color purpleLight = Color(0xFF53437A); // Deep readable violet for text and icons on light surfaces
  static const Color purpleDark = Color(0xFF3F3260); // Deep subtle plum-purple
  static const Color purpleGlow = Color(0x226B5B95);

  // Emerald Success & WhatsApp
  static const Color emerald = Color(0xFF059669);
  static const Color emeraldLight = Color(0xFF10B981);
  static const Color emeraldDark = Color(0xFF047857);
  static const Color whatsapp = Color(0xFF16A34A);

  // Typography & Content (Deep high-contrast Slate for readability)
  static const Color textPrimary = Color(0xFF0F172A); // Slate-900 (crisp, readable)
  static const Color textSecondary = Color(0xFF475569); // Slate-600
  static const Color textMuted = Color(0xFF64748B); // Slate-500

  // Error & Status
  static const Color error = Color(0xFFDC2626);
  static const Color errorBg = Color(0xFFFEF2F2);
  static const Color errorBorder = Color(0xFFFECACA);

  // Compatibility aliases
  static const Color primary = gold;
  static const Color primaryLight = goldLight;

  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: gold,
        secondary: purple,
        surface: surface,
        error: error,
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        centerTitle: false,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceElevated,
        hintStyle: const TextStyle(color: textMuted, fontSize: 13),
        labelStyle: const TextStyle(color: textSecondary, fontSize: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: surfaceCardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: surfaceCardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: gold, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: Colors.white,
          elevation: 2,
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 0.3),
        ),
      ),
    );
  }

  // Backwards compatibility aliases
  static ThemeData light() => lightTheme();
  static ThemeData darkTheme() => lightTheme();
}
