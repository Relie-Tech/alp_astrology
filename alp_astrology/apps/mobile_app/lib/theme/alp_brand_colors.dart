import 'package:flutter/material.dart';

/// ALP Astrology brand color tokens.
abstract final class AlpBrandColors {
  static const Color gradientStart = Color(0xFFFDB937);
  static const Color gradientEnd = Color(0xFFE05615);
  static const Color primary = Color(0xFFE05615);
  static const Color secondary = Color(0xFFFDB937);
  static const Color background = Color(0xFFF6F7FB);
  static const Color card = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1E2129);
  static const Color textSecondary = Color(0xFF5E6573);
  static const Color footerLink = Color(0xFF8C93A0);

  /// Home content area — crisp warm pearl ivory.
  static const Color homeCream = Color(0xFFFAF9F6);

  /// Gold/bronze accent for home grid icons and labels.
  static const Color homeGold = Color(0xFFA67512);
  static const Color homeGoldLight = Color(0xFFD4A853);
  static const Color homeGoldBorder = Color(0xFFEADBCE);

  /// Astrological status colors (Exalted, Debilitated, Retrograde, Auspicious).
  static const Color statusExalted = Color(0xFF2E7D32);
  static const Color statusDebilitated = Color(0xFFC62828);
  static const Color statusRetrograde = Color(0xFF6A1B9A);
  static const Color statusAuspicious = Color(0xFF1B7F4B);

  /// Tithi soonya (விஷ சூன்யம்) rasi cell fill on charts.
  static const Color soonyaRasiFill = Color(0xFFE2E4E9);

  /// Slightly darker edge for soonya cells.
  static const Color soonyaRasiBorder = Color(0xFF9EA3AE);

  static const LinearGradient homeGoldGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: <Color>[homeGoldLight, homeGold],
  );

  /// Soft, modern ambient card shadow.
  static List<BoxShadow> homeCardShadow = <BoxShadow>[
    BoxShadow(
      color: const Color(0x0C1F1607),
      blurRadius: 16,
      offset: const Offset(0, 4),
      spreadRadius: -1,
    ),
    BoxShadow(
      color: const Color(0x06000000),
      blurRadius: 4,
      offset: const Offset(0, 1),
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

  static List<BoxShadow> cardShadow = homeCardShadow;

  /// Crisp banner edge — no heavy orange glow / blur.
  static List<BoxShadow> bannerShadow = <BoxShadow>[
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.08),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> selectedCardShadow = <BoxShadow>[
    BoxShadow(
      color: gradientEnd.withValues(alpha: 0.22),
      blurRadius: 14,
      offset: const Offset(0, 4),
      spreadRadius: 1,
    ),
  ];

  @Deprecated('Use bannerShadow or selectedCardShadow')
  static List<BoxShadow> headerShadow = bannerShadow;
}
