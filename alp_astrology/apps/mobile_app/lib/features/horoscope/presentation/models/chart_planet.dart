import 'chart_display_style.dart';
import '../mappers/astrology_display_mapper.dart';

/// A graha or marker displayed inside a chart house.
class ChartPlanet {
  /// Creates [ChartPlanet].
  const ChartPlanet({
    required this.name,
    required this.englishAbbreviation,
    required this.tamilAbbreviation,
    this.isRetrograde = false,
    this.isLagna = false,
    this.degreeInSign,
    this.textRed = false,
  });

  /// Canonical body name (Sun, Moon, Lagna).
  final String name;

  /// English abbreviation (Su, Mo, Lag).
  final String englishAbbreviation;

  /// Tamil abbreviation (சூ, சந், லக்).
  final String tamilAbbreviation;

  /// Whether the graha is retrograde.
  final bool isRetrograde;

  /// Whether this entry is the lagna marker.
  final bool isLagna;

  /// Sidereal degree within the current sign (0–30).
  final double? degreeInSign;

  /// When true, planet label uses red text (e.g. Rule 5).
  final bool textRed;

  /// Display label based on [useTamil] and [style].
  String label({
    required bool useTamil,
    ChartDisplayStyle style = ChartDisplayStyle.standard,
  }) {
    if (style == ChartDisplayStyle.desktopCompact) {
      return desktopLabel(useTamil: useTamil);
    }

    final base = isLagna
        ? AstrologyDisplayMapper.compactPlanet('Lagna', isEnglish: !useTamil)
        : (useTamil ? tamilAbbreviation : englishAbbreviation);
    if (isRetrograde && !isLagna) {
      return '$base(R)';
    }
    return base;
  }

  /// Desktop compact chart cell label (Tamil, `+` retrograde, shadow parens).
  String desktopLabel({required bool useTamil}) {
    if (isLagna) {
      return AstrologyDisplayMapper.compactPlanet(
        'Lagna',
        isEnglish: !useTamil,
      );
    }

    if (!useTamil) {
      final base = AstrologyDisplayMapper.compactPlanet(
        name,
        isEnglish: true,
      );
      if (name == 'Rahu' || name == 'Ketu' || name == 'Jupiter') {
        return '($base)';
      }
      if (isRetrograde) {
        return '$base+';
      }
      return base;
    }

    if (name == 'Rahu') {
      return '(ரா)';
    }
    if (name == 'Ketu') {
      return '(கே)';
    }
    if (name == 'Jupiter') {
      return '(குரு)';
    }

    final base = AstrologyDisplayMapper.compactPlanet(name, isEnglish: false);
    if (isRetrograde) {
      return '$base+';
    }
    return base;
  }

  /// Compact degree label for chart cells, e.g. `15°23'`.
  String? degreeLabel() {
    final degree = degreeInSign;
    if (degree == null) {
      return null;
    }

    final degrees = degree.floor().clamp(0, 29);
    final minutes = ((degree - degrees) * 60).floor().clamp(0, 59);
    return '${degrees.toString().padLeft(2, '0')}°${minutes.toString().padLeft(2, '0')}\'';
  }
}
