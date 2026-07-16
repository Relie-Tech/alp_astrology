import 'package:flutter/material.dart';

/// Matte, cool-toned dasha row colors for PD / Sookshma / Prana levels.
class DashaColorMapper {
  const DashaColorMapper._();

  static const Color hierarchyText = Color(0xFFC62828);
  static const Color matteForeground = Color(0xFFF7F5F2);

  /// Base matte palette — muted, low-saturation graha tones.
  static const Map<String, Color> _matteByLord = <String, Color>{
    'Sun': Color(0xFF9A5E58),
    'Moon': Color(0xFF5F7D6A),
    'Mars': Color(0xFF7A6289),
    'Mercury': Color(0xFF6B7A62),
    'Jupiter': Color(0xFF9A7A52),
    'Venus': Color(0xFF946B82),
    'Saturn': Color(0xFF4F5A6E),
    'Rahu': Color(0xFF5E7491),
    'Ketu': Color(0xFF7A7168),
  };

  /// Matte PD header — slightly deeper than sookshma for the same lord.
  static Color pratyantardashaBackground(String lord) {
    final base = _matteByLord[lord] ?? const Color(0xFF5C6778);
    return Color.alphaBlend(
      const Color(0x33000000),
      base,
    );
  }

  /// Matte sookshma row background.
  static Color sookshmaBackground(String lord) {
    return _matteByLord[lord] ?? const Color(0xFF6B7585);
  }

  /// Matte prana row — softer wash of the graha tone.
  static Color pranaBackground(String lord) {
    final base = _matteByLord[lord] ?? const Color(0xFF6B7585);
    return Color.alphaBlend(
      const Color(0x1AFFFFFF),
      base,
    );
  }

  /// Readable text on matte colored rows.
  static Color onMatteBackground(Color background) {
    return background.computeLuminance() > 0.42
        ? const Color(0xFF2C3140)
        : matteForeground;
  }

  /// Subtle current-period tint while keeping the graha hue.
  static Color currentPeriodTint(Color base) {
    return Color.lerp(base, const Color(0xFFFFF9F2), 0.28) ?? base;
  }

  /// Border accent for the active PD / sookshma / prana row.
  static Color currentPeriodBorder(Color base) {
    return Color.lerp(base, Colors.white, 0.35) ?? base;
  }

  /// Left accent bar for MD / AD rows.
  static Color lordAccent(String lord) {
    return _matteByLord[lord] ?? const Color(0xFF6B7585);
  }
}
