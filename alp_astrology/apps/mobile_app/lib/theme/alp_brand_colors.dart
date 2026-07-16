import 'package:flutter/material.dart';

/// ALP Astrology brand color tokens.
abstract final class AlpBrandColors {
  static const Color gradientStart = Color(0xFFFDC64F);
  static const Color gradientEnd = Color(0xFFE36200);
  static const Color primary = Color(0xFFE36200);
  static const Color secondary = Color(0xFFFDC64F);
  static const Color background = Color(0xFFF2F3F7);
  static const Color card = Color(0xFFF8F9FC);
  static const Color textPrimary = Color(0xFF222222);
  static const Color textSecondary = Color(0xFF6B6B6B);
  static const Color footerLink = Color(0xFF8A8A8A);

  /// Home content area — warm cream (reference mock).
  static const Color homeCream = Color(0xFFFDF8F3);

  /// Gold/bronze accent for home grid icons and labels.
  static const Color homeGold = Color(0xFFB8860B);
  static const Color homeGoldLight = Color(0xFFD4A853);
  static const Color homeGoldBorder = Color(0xFFE8D5B0);

  /// Tithi soonya (விஷ சூன்யம்) rasi cell fill on charts.
  static const Color soonyaRasiFill = Color(0xFFB0B0B0);

  /// Slightly darker edge for soonya cells.
  static const Color soonyaRasiBorder = Color(0xFF909090);

  static const LinearGradient homeGoldGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: <Color>[homeGoldLight, homeGold],
  );

  static List<BoxShadow> homeCardShadow = <BoxShadow>[
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 14,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color(0x0D000000),
      blurRadius: 4,
      offset: Offset(0, 1),
    ),
  ];

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: <Color>[gradientStart, gradientEnd],
  );

  static const LinearGradient primaryGradientVertical = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[gradientStart, gradientEnd],
  );

  static List<BoxShadow> cardShadow = <BoxShadow>[];

  /// Crisp banner edge — no heavy orange glow / blur.
  static List<BoxShadow> bannerShadow = <BoxShadow>[
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.06),
      blurRadius: 8,
      offset: const Offset(0, 3),
    ),
  ];

  static List<BoxShadow> selectedCardShadow = <BoxShadow>[
    BoxShadow(
      color: gradientEnd.withValues(alpha: 0.28),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  @Deprecated('Use bannerShadow or selectedCardShadow')
  static List<BoxShadow> headerShadow = bannerShadow;
}
