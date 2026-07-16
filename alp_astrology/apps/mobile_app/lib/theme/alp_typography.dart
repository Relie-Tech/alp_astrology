import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../features/settings/presentation/controllers/app_language_controller.dart';
import 'alp_brand_colors.dart';

/// ALP bilingual typography — one UI font per active language.
///
/// **English:** [englishFont] — crisp numerals, dense tables, small-size clarity.
/// **Tamil:** [tamilFont] — full Tamil glyph coverage, readable vowel marks.
abstract final class AlpTypography {
  static const String englishFont = 'Inter';
  static const String tamilFont = 'Noto Sans Tamil';

  /// English UI text (Inter).
  static TextStyle english([TextStyle? textStyle]) =>
      GoogleFonts.inter(textStyle: textStyle);

  /// Tamil UI text (Noto Sans Tamil).
  static TextStyle tamil([TextStyle? textStyle]) =>
      GoogleFonts.notoSansTamil(textStyle: textStyle);

  /// Picks the active UI font for [isEnglish].
  static TextStyle forLanguage({
    required bool isEnglish,
    TextStyle? textStyle,
  }) =>
      isEnglish ? english(textStyle) : tamil(textStyle);

  /// Material [TextTheme] for the active language (never merges both families).
  static TextTheme textTheme({
    required bool isEnglish,
    TextTheme? base,
  }) {
    final seed = base ?? ThemeData.light().textTheme;
    final themed = (isEnglish
            ? GoogleFonts.interTextTheme
            : GoogleFonts.notoSansTamilTextTheme)(seed)
        .apply(
      bodyColor: AlpBrandColors.textPrimary,
      displayColor: AlpBrandColors.textPrimary,
    );

    if (isEnglish) {
      return themed;
    }

    return themed.copyWith(
      displayLarge: _tamilLineHeight(themed.displayLarge),
      displayMedium: _tamilLineHeight(themed.displayMedium),
      displaySmall: _tamilLineHeight(themed.displaySmall),
      headlineLarge: _tamilLineHeight(themed.headlineLarge),
      headlineMedium: _tamilLineHeight(themed.headlineMedium),
      headlineSmall: _tamilLineHeight(themed.headlineSmall),
      titleLarge: _tamilLineHeight(themed.titleLarge),
      titleMedium: _tamilLineHeight(themed.titleMedium),
      titleSmall: _tamilLineHeight(themed.titleSmall),
      bodyLarge: _tamilLineHeight(themed.bodyLarge),
      bodyMedium: _tamilLineHeight(themed.bodyMedium),
      bodySmall: _tamilLineHeight(themed.bodySmall),
      labelLarge: _tamilLineHeight(themed.labelLarge),
      labelMedium: _tamilLineHeight(themed.labelMedium),
      labelSmall: _tamilLineHeight(themed.labelSmall),
    );
  }

  /// Tabular figures for degree / time columns (English); unchanged for Tamil.
  static TextStyle tabular({
    required bool isEnglish,
    TextStyle? textStyle,
  }) {
    final style = forLanguage(isEnglish: isEnglish, textStyle: textStyle);
    if (!isEnglish) {
      return style;
    }
    return style.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static TextStyle? _tamilLineHeight(TextStyle? style) {
    if (style == null) {
      return null;
    }
    return style.copyWith(height: (style.height ?? 1.25) + 0.1);
  }
}

/// Language-aware text styles from [BuildContext].
extension AlpTypographyContext on BuildContext {
  bool get isEnglishAppLanguage => appLanguageNotifier.value == 'en';

  TextStyle alpFont([TextStyle? textStyle]) => AlpTypography.forLanguage(
        isEnglish: isEnglishAppLanguage,
        textStyle: textStyle,
      );
}
