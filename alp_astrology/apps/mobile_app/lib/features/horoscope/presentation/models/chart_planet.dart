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
    this.signName,
    this.isExalted = false,
    this.isDebilitated = false,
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

  /// Sign name where this planet resides (e.g. 'Mesha', 'Vrishabha').
  final String? signName;

  /// Explicitly marked exalted (*).
  final bool isExalted;

  /// Explicitly marked debilitated (-).
  final bool isDebilitated;

  /// Display label based on [useTamil], [style], and optional [showSpecialSymbols].
  ///
  /// When [showSpecialSymbols] is true (Paid version):
  /// - Exalted planets get `*` (e.g. `சூ*`, `Su*`)
  /// - Debilitated planets get `-` (e.g. `சூ-`, `Su-`)
  /// - Shadow planets (Rahu, Ketu) get `()` (e.g. `(ரா)`, `(Ra)`)
  /// - Retrograde planets get `()` (e.g. `(குரு)`, `(Ju)`, `(குரு)*`)
  ///
  /// When [showSpecialSymbols] is false (Free version):
  /// - Clean base name is returned (e.g. `சூ`, `Su`, `ரா`, `Ra`) without `*`, `-`, `()`.
  ///
  /// When [showSpecialSymbols] is null:
  /// - Preserves legacy output for backward compatibility.
  String label({
    required bool useTamil,
    ChartDisplayStyle style = ChartDisplayStyle.standard,
    bool? showSpecialSymbols,
  }) {
    if (isLagna) {
      return AstrologyDisplayMapper.compactPlanet('Lagna', isEnglish: !useTamil);
    }
    if (name == 'ALP' || name == 'ARP' || name == 'AB') {
      return name;
    }

    if (style == ChartDisplayStyle.desktopCompact && showSpecialSymbols == null) {
      return desktopLabel(useTamil: useTamil);
    }

    final isNode = name == 'Rahu' ||
        name == 'Ketu' ||
        name == 'ராகு' ||
        name == 'கேது' ||
        englishAbbreviation == 'Ra' ||
        englishAbbreviation == 'Ke' ||
        tamilAbbreviation == 'ரா' ||
        tamilAbbreviation == 'கே';

    final base = isLagna
        ? AstrologyDisplayMapper.compactPlanet('Lagna', isEnglish: !useTamil)
        : (useTamil ? tamilAbbreviation : englishAbbreviation);

    // Free version (showSpecialSymbols == false): clean base name without symbols
    if (showSpecialSymbols == false) {
      return base
          .replaceAll('(', '')
          .replaceAll(')', '')
          .replaceAll('*', '')
          .replaceAll('-', '')
          .replaceAll('+', '')
          .replaceAll('(R)', '')
          .trim();
    }

    // Paid version (showSpecialSymbols == true):
    if (showSpecialSymbols == true) {
      var clean = base
          .replaceAll('(', '')
          .replaceAll(')', '')
          .replaceAll('*', '')
          .replaceAll('-', '')
          .replaceAll('+', '')
          .replaceAll('(R)', '')
          .trim();

      // 1. Shadow planets or retrograde planets get parentheses ()
      if (isNode || isRetrograde) {
        clean = '($clean)';
      }

      // 2. Exalted (*) or Debilitated (-)
      final exalted = isExalted || checkExalted(name, signName);
      final debilitated = isDebilitated || checkDebilitated(name, signName);
      if (exalted) {
        clean = '$clean*';
      } else if (debilitated) {
        clean = '$clean-';
      }

      return clean;
    }

    // Legacy fallback (when showSpecialSymbols == null)
    if (isRetrograde && !isLagna && !isNode) {
      return '$base(R)';
    }
    return base;
  }

  /// Desktop compact chart cell label (Tamil, `+` retrograde, shadow parens).
  String desktopLabel({
    required bool useTamil,
    bool? showSpecialSymbols,
  }) {
    if (showSpecialSymbols != null) {
      return label(
        useTamil: useTamil,
        style: ChartDisplayStyle.desktopCompact,
        showSpecialSymbols: showSpecialSymbols,
      );
    }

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

  /// Checks whether [planetName] is in its exaltation sign [signName].
  static bool checkExalted(String planetName, String? signName) {
    if (signName == null) return false;
    final normalizedSign = _normalizeSignName(signName);
    switch (_normalizePlanetName(planetName)) {
      case 'Sun':
        return normalizedSign == 'Mesha';
      case 'Moon':
        return normalizedSign == 'Vrishabha';
      case 'Mars':
        return normalizedSign == 'Makara';
      case 'Mercury':
        return normalizedSign == 'Kanya';
      case 'Jupiter':
        return normalizedSign == 'Karka';
      case 'Venus':
        return normalizedSign == 'Meena';
      case 'Saturn':
        return normalizedSign == 'Tula';
      default:
        return false;
    }
  }

  /// Checks whether [planetName] is in its debilitation sign [signName].
  static bool checkDebilitated(String planetName, String? signName) {
    if (signName == null) return false;
    final normalizedSign = _normalizeSignName(signName);
    switch (_normalizePlanetName(planetName)) {
      case 'Sun':
        return normalizedSign == 'Tula';
      case 'Moon':
        return normalizedSign == 'Vrischika';
      case 'Mars':
        return normalizedSign == 'Karka';
      case 'Mercury':
        return normalizedSign == 'Meena';
      case 'Jupiter':
        return normalizedSign == 'Makara';
      case 'Venus':
        return normalizedSign == 'Kanya';
      case 'Saturn':
        return normalizedSign == 'Mesha';
      default:
        return false;
    }
  }

  static String _normalizePlanetName(String name) {
    switch (name) {
      case 'Sun':
      case 'சூரியன்':
      case 'சூ':
        return 'Sun';
      case 'Moon':
      case 'சந்திரன்':
      case 'சந்':
        return 'Moon';
      case 'Mars':
      case 'செவ்வாய்':
      case 'செவ்':
        return 'Mars';
      case 'Mercury':
      case 'புதன்':
      case 'புத':
        return 'Mercury';
      case 'Jupiter':
      case 'குரு':
      case 'வியாழன்':
        return 'Jupiter';
      case 'Venus':
      case 'சுக்கிரன்':
      case 'சுக்':
        return 'Venus';
      case 'Saturn':
      case 'சனி':
        return 'Saturn';
      case 'Rahu':
      case 'ராகு':
      case 'ரா':
        return 'Rahu';
      case 'Ketu':
      case 'கேது':
      case 'கே':
        return 'Ketu';
      default:
        return name;
    }
  }

  static String _normalizeSignName(String signName) {
    switch (signName) {
      case 'Aries':
      case 'மேஷம்':
      case 'Mesha':
        return 'Mesha';
      case 'Taurus':
      case 'ரிஷபம்':
      case 'Vrishabha':
        return 'Vrishabha';
      case 'Gemini':
      case 'மிதுனம்':
      case 'Mithuna':
        return 'Mithuna';
      case 'Cancer':
      case 'கடகம்':
      case 'Karka':
        return 'Karka';
      case 'Leo':
      case 'சிம்மம்':
      case 'Simha':
        return 'Simha';
      case 'Virgo':
      case 'கன்னி':
      case 'Kanya':
        return 'Kanya';
      case 'Libra':
      case 'துலாம்':
      case 'Tula':
        return 'Tula';
      case 'Scorpio':
      case 'விருச்சிகம்':
      case 'Vrischika':
        return 'Vrischika';
      case 'Sagittarius':
      case 'தனுசு':
      case 'Dhanu':
        return 'Dhanu';
      case 'Capricorn':
      case 'மகரம்':
      case 'Makara':
        return 'Makara';
      case 'Aquarius':
      case 'கும்பம்':
      case 'Kumbha':
        return 'Kumbha';
      case 'Pisces':
      case 'மீனம்':
      case 'Meena':
        return 'Meena';
      default:
        return signName;
    }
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
