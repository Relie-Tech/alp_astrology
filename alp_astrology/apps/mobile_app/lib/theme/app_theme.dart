import 'package:flutter/material.dart';

import 'alp_brand_colors.dart';
import 'alp_neumorphism.dart';
import 'alp_typography.dart';

/// Application theme for ALP Astrology.
abstract final class AppTheme {
  /// Light background used across primary screens.
  static const Color scaffoldBackground = AlpBrandColors.background;

  /// Brand primary accent.
  static const Color primary = AlpBrandColors.primary;

  /// Light theme — Material 3, language-aware typography.
  static ThemeData light({required bool isEnglish}) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AlpBrandColors.primary,
      brightness: Brightness.light,
      primary: AlpBrandColors.primary,
      secondary: AlpBrandColors.secondary,
      surface: AlpBrandColors.background,
      onSurface: AlpBrandColors.textPrimary,
    );

    final textTheme = AlpTypography.textTheme(isEnglish: isEnglish);
    final titleStyle = AlpTypography.forLanguage(
      isEnglish: isEnglish,
      textStyle: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AlpBrandColors.textPrimary,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AlpNeumorphism.surface,
      fontFamily: isEnglish
          ? AlpTypography.english().fontFamily
          : AlpTypography.tamil().fontFamily,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: AlpBrandColors.background,
        foregroundColor: AlpBrandColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: titleStyle,
      ),
      cardTheme: CardThemeData(
        color: AlpBrandColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: AlpTypography.forLanguage(
          isEnglish: isEnglish,
          textStyle: TextStyle(
            fontSize: 14,
            color: AlpBrandColors.textSecondary.withValues(alpha: 0.9),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: Colors.black.withValues(alpha: 0.06),
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        contentTextStyle: AlpTypography.forLanguage(
          isEnglish: isEnglish,
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
