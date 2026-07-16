import 'package:flutter/material.dart';

import '../../../../shared/layout/alp_breakpoints.dart';

/// Responsive home grid + card sizing derived from viewport and text scale.
class AlpHomeLayoutMetrics {
  const AlpHomeLayoutMetrics({
    required this.gridSpacing,
    required this.cardRadius,
    required this.cardHeight,
    required this.cardPaddingH,
    required this.cardPaddingV,
    required this.menuFontSize,
    required this.iconBoxSize,
    required this.iconSize,
    required this.iconGap,
  });

  final double gridSpacing;
  final double cardRadius;
  final double cardHeight;
  final double cardPaddingH;
  final double cardPaddingV;
  final double menuFontSize;
  final double iconBoxSize;
  final double iconSize;
  final double iconGap;

  static const double _borderAllowance = 3;
  static const double _heightBuffer = 14;

  static AlpHomeLayoutMetrics of(
    BuildContext context, {
    required bool isEnglish,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    final textScaler = MediaQuery.textScalerOf(context);

    final gridSpacing = width >= AlpBreakpoints.tablet ? 16.0 : 14.0;
    final cardRadius = width <= AlpBreakpoints.w320 ? 16.0 : 20.0;
    final cardPaddingH = width <= AlpBreakpoints.w320 ? 10.0 : 14.0;
    final cardPaddingV = width <= AlpBreakpoints.w320 ? 8.0 : 10.0;
    final iconBoxSize = width <= AlpBreakpoints.w320 ? 38.0 : 42.0;
    final iconSize = width <= AlpBreakpoints.w320 ? 19.0 : 21.0;
    final iconGap = width <= AlpBreakpoints.w320 ? 6.0 : 8.0;

    final menuFontSize = width <= AlpBreakpoints.w320 ? 13.0 : 14.0;
    const lineHeightFactor = 1.2;
    final scaledLineHeight =
        textScaler.scale(menuFontSize * lineHeightFactor);
    final titleBlockHeight = scaledLineHeight * 2;

    final cardHeight = _borderAllowance +
        cardPaddingV * 2 +
        iconBoxSize +
        iconGap +
        titleBlockHeight +
        _heightBuffer;

    return AlpHomeLayoutMetrics(
      gridSpacing: gridSpacing,
      cardRadius: cardRadius,
      cardHeight: cardHeight,
      cardPaddingH: cardPaddingH,
      cardPaddingV: cardPaddingV,
      menuFontSize: menuFontSize,
      iconBoxSize: iconBoxSize,
      iconSize: iconSize,
      iconGap: iconGap,
    );
  }
}
