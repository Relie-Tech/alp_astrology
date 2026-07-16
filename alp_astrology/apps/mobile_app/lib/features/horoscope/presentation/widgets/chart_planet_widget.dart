import 'package:flutter/material.dart';

import '../../../../shared/widgets/alp_brand_text.dart';
import '../models/chart_display_style.dart';
import '../models/chart_planet.dart';

/// Single planet abbreviation inside a chart house.
class ChartPlanetWidget extends StatelessWidget {
  /// Creates [ChartPlanetWidget].
  const ChartPlanetWidget({
    required this.planet,
    required this.useTamil,
    this.showDegrees = true,
    this.displayStyle = ChartDisplayStyle.standard,
    this.lightText = false,
    this.gradientPlanetName = 'ALP',
    super.key,
  });

  /// Planet to render.
  final ChartPlanet planet;

  /// Whether Tamil abbreviations are shown.
  final bool useTamil;

  /// When false, degree arc is hidden (free rasi chart).
  final bool showDegrees;

  /// Standard mobile vs desktop compact layout.
  final ChartDisplayStyle displayStyle;

  /// White label on red Rule4 cells.
  final bool lightText;

  /// Planet name that gets the theme gradient (e.g. `ALP` or `ARP`).
  final String gradientPlanetName;

  @override
  Widget build(BuildContext context) {
    final isDesktop = displayStyle == ChartDisplayStyle.desktopCompact;
    final label = planet.label(useTamil: useTamil, style: displayStyle);
    if (label.isEmpty) {
      return const SizedBox.shrink();
    }

    final baseFontSize =
        useTamil ? (isDesktop ? 13.0 : 12.0) : (isDesktop ? 13.5 : 13.0);

    final Color textColor;
    if (lightText) {
      textColor = Colors.white;
    } else if (planet.textRed) {
      textColor = const Color(0xFFD32F2F);
    } else {
      textColor = Colors.black;
    }

    final mainStyle = TextStyle(
      fontSize: baseFontSize,
      fontWeight: FontWeight.w600,
      color: textColor,
      height: 1.15,
    );

    final degreeText =
        showDegrees && !isDesktop ? planet.degreeLabel() : null;

    if (planet.name == gradientPlanetName) {
      return _gradientLabel(label, mainStyle, degreeText, baseFontSize);
    }

    if (planet.name == 'ALP' ||
        planet.name == 'ARP' ||
        planet.name == 'AB') {
      return Text(
        label,
        textAlign: TextAlign.center,
        style: mainStyle.copyWith(fontWeight: FontWeight.w800),
      );
    }

    return Text.rich(
      textAlign: TextAlign.center,
      TextSpan(
        children: _labelSpans(
          label: label,
          style: mainStyle,
          degreeText: degreeText,
          baseFontSize: baseFontSize,
        ),
      ),
    );
  }

  List<InlineSpan> _labelSpans({
    required String label,
    required TextStyle style,
    required String? degreeText,
    required double baseFontSize,
  }) {
    final spans = <InlineSpan>[TextSpan(text: label, style: style)];

    if (degreeText != null) {
      spans.add(
        TextSpan(
          text: ' $degreeText',
          style: style.copyWith(
            fontSize: baseFontSize - 1.5,
            fontWeight: FontWeight.w500,
            color: lightText
                ? Colors.white.withValues(alpha: 0.9)
                : planet.textRed
                    ? const Color(0xFFD32F2F).withValues(alpha: 0.9)
                    : Colors.black.withValues(alpha: 0.82),
          ),
        ),
      );
    }

    return spans;
  }

  Widget _gradientLabel(
    String label,
    TextStyle style,
    String? degreeText,
    double baseFontSize,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AlpGradientText(
          text: label,
          style: style.copyWith(fontWeight: FontWeight.w800),
        ),
        if (degreeText != null)
          Text(
            ' $degreeText',
            style: style.copyWith(
              fontSize: baseFontSize - 1.5,
              fontWeight: FontWeight.w500,
              color: Colors.black.withValues(alpha: 0.82),
            ),
          ),
      ],
    );
  }
}
