import 'package:flutter/material.dart';

import '../../../../theme/alp_brand_colors.dart';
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
    this.showSpecialSymbols,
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

  /// When true, shows special dignity symbols (*, -, ()) in paid version.
  /// If null, defaults to [showDegrees] (which is true in paid tier, false in free tier).
  final bool? showSpecialSymbols;

  @override
  Widget build(BuildContext context) {
    final effectiveSpecialSymbols = showSpecialSymbols ?? showDegrees;
    final isDesktop = displayStyle == ChartDisplayStyle.desktopCompact;
    final label = planet.label(
      useTamil: useTamil,
      style: displayStyle,
      showSpecialSymbols: effectiveSpecialSymbols,
    );
    if (label.isEmpty) {
      return const SizedBox.shrink();
    }

    final baseFontSize =
        useTamil ? (isDesktop ? 18.0 : 16.5) : (isDesktop ? 18.5 : 17.0);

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
      fontWeight: FontWeight.w700,
      color: textColor,
      height: 1.15,
    );

    final degreeText =
        showDegrees && !isDesktop ? planet.degreeLabel() : null;

    if (planet.name == 'ALP' ||
        planet.name == 'ARP' ||
        planet.name == 'AB' ||
        planet.name == gradientPlanetName) {
      final isAlp = planet.name == 'ALP';
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          gradient: isAlp
              ? const LinearGradient(
                  colors: [Color(0xFF6B21A8), Color(0xFF9333EA)],
                )
              : const LinearGradient(
                  colors: [Color(0xFFD97706), Color(0xFFB45309)],
                ),
          borderRadius: BorderRadius.circular(5),
          boxShadow: [
            BoxShadow(
              color: (isAlp ? const Color(0xFF7C3AED) : const Color(0xFFD97706))
                  .withValues(alpha: 0.35),
              blurRadius: 4,
              offset: const Offset(0, 1.5),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: baseFontSize + 2,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
            if (degreeText != null)
              Text(
                ' $degreeText',
                style: TextStyle(
                  fontSize: baseFontSize - 0.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withValues(alpha: 0.95),
                ),
              ),
          ],
        ),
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
          isDesktop: isDesktop,
          showSpecialSymbols: effectiveSpecialSymbols,
        ),
      ),
    );
  }

  List<InlineSpan> _labelSpans({
    required String label,
    required TextStyle style,
    required String? degreeText,
    required double baseFontSize,
    required bool isDesktop,
    required bool showSpecialSymbols,
  }) {
    final spans = <InlineSpan>[];

    // If planet is retrograde and not lagna or node, style the (R) / (வ) badge
    final isNode = planet.name == 'Rahu' ||
        planet.name == 'Ketu' ||
        planet.name == 'ராகு' ||
        planet.name == 'கேது';

    if (!showSpecialSymbols) {
      // Free version: clean base abbreviation with no parens, badges, or signs
      final clean = label
          .replaceAll('(R)', '')
          .replaceAll('+', '')
          .replaceAll('*', '')
          .replaceAll('-', '')
          .replaceAll('(', '')
          .replaceAll(')', '')
          .trim();
      spans.add(TextSpan(text: clean, style: style));
    } else if (planet.isRetrograde && !planet.isLagna && !isNode) {
      // In paid version with special symbols:
      // If label already contains parentheses (e.g. `(குரு)` or `(குரு)*` or `(Ju)*`), display directly!
      if (label.contains('(')) {
        spans.add(TextSpan(text: label, style: style));
      } else {
        final baseText = label.replaceAll('(R)', '').replaceAll('+', '');
        spans.add(TextSpan(text: baseText, style: style));
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              margin: const EdgeInsets.only(left: 1.5),
              padding: const EdgeInsets.symmetric(horizontal: 2.5, vertical: 0.5),
              decoration: BoxDecoration(
                color: AlpBrandColors.statusRetrograde.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(3),
              ),
              child: Text(
                isDesktop ? '+' : (useTamil ? 'வ' : 'R'),
                style: TextStyle(
                  fontSize: baseFontSize - 2.8,
                  fontWeight: FontWeight.w800,
                  color: AlpBrandColors.statusRetrograde,
                  height: 1,
                ),
              ),
            ),
          ),
        );
      }
    } else {
      spans.add(TextSpan(text: label, style: style));
    }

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
}
