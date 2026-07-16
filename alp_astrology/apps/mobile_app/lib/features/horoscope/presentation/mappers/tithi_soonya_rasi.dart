import '../../engine/utils/zodiac_sign.dart';

/// Birth-tithi விஷ சூன்ய ராசிகள் for Rasi-chart highlighting.
///
/// **Source table:** திதிகளின் விஷ சூன்ய ராசிகள் (user reference).
/// Tithi is resolved from Moon−Sun elongation (12° start/end windows).
/// Purnima / Amavasya have no soonya signs.
abstract final class TithiSoonyaRasi {
  static const double tithiSpanDegrees = 12;

  static const List<String> tithiNames = <String>[
    'Pratipada', // பிரதமை
    'Dwitiya', // துவிதியை
    'Tritiya', // திருதியை
    'Chaturthi', // சதுர்த்தி
    'Panchami', // பஞ்சமி
    'Shashthi', // சஷ்டி
    'Saptami', // சப்தமி
    'Ashtami', // அஷ்டமி
    'Navami', // நவமி
    'Dashami', // தசமி
    'Ekadashi', // ஏகாதசி
    'Dwadashi', // துவாதசி
    'Trayodashi', // திரயோதசி
    'Chaturdashi', // சதுர்த்தசி
    'Purnima', // பௌர்ணமி / அமாவாசை
  ];

  /// Index 0 = பிரதமை … 13 = சதுர்த்தசி; 14 = பௌர்ணமி/அமாவாசை (none).
  ///
  /// Sign names use [ZodiacSign.names] (Mesha…Meena).
  static const List<List<String>> _vishaSoonyaByTithi = <List<String>>[
    <String>['Tula', 'Makara'], // 1 பிரதமை — துலாம், மகரம்
    <String>['Dhanu', 'Meena'], // 2 துவிதியை — தனுசு, மீனம்
    <String>['Makara', 'Simha'], // 3 திருதியை — மகரம், சிம்மம்
    <String>['Kumbha', 'Vrishabha'], // 4 சதுர்த்தி — கும்பம், ரிஷபம்
    <String>['Mithuna', 'Kanya'], // 5 பஞ்சமி — மிதுனம், கன்னி
    <String>['Mesha', 'Simha'], // 6 சஷ்டி — மேஷம், சிம்மம்
    <String>['Dhanu', 'Karka'], // 7 சப்தமி — தனுசு, கடகம்
    <String>['Mithuna', 'Kanya'], // 8 அஷ்டமி — மிதுனம், கன்னி
    <String>['Vrischika', 'Simha'], // 9 நவமி — விருச்சிகம், சிம்மம்
    <String>['Vrischika', 'Simha'], // 10 தசமி — விருச்சிகம், சிம்மம்
    <String>['Dhanu', 'Meena'], // 11 ஏகாதசி — தனுசு, மீனம்
    <String>['Tula', 'Makara'], // 12 துவாதசி — துலாம், மகரம்
    <String>['Vrishabha', 'Simha'], // 13 திரயோதசி — ரிஷபம், சிம்மம்
    <String>['Dhanu', 'Meena', 'Mithuna', 'Kanya'], // 14 சதுர்த்தசி
    <String>[], // பௌர்ணமி / அமாவாசை
  ];

  /// Soonya sign names for birth [sunLongitude] / [moonLongitude] (sidereal).
  static Set<String> signsForLongitudes({
    required double sunLongitude,
    required double moonLongitude,
  }) {
    return Set<String>.from(resolve(sunLongitude, moonLongitude).soonyaSigns);
  }

  /// Full birth-tithi resolve including 12° start/end elongation bounds.
  static TithiSoonyaResolve resolve(
    double sunLongitude,
    double moonLongitude,
  ) {
    final elongation = _normalize(moonLongitude - sunLongitude);
    final index = (elongation / tithiSpanDegrees).floor().clamp(0, 29);
    final withinHalf = index % 15;
    final startElongation = index * tithiSpanDegrees;
    final endElongation = (index + 1) * tithiSpanDegrees;
    final isShukla = elongation < 180;
    final name = tithiNames[withinHalf];
    final label = withinHalf == 14
        ? (isShukla ? 'Shukla Purnima' : 'Krishna Amavasya')
        : '${isShukla ? 'Shukla' : 'Krishna'} $name';

    return TithiSoonyaResolve(
      elongationDegrees: elongation,
      tithiIndex: index,
      tithiIndexInPaksha: withinHalf,
      isShuklaPaksha: isShukla,
      tithiName: name,
      tithiLabel: label,
      startElongationDegrees: startElongation,
      endElongationDegrees: endElongation,
      soonyaSigns: List<String>.unmodifiable(_vishaSoonyaByTithi[withinHalf]),
    );
  }

  /// Validates sign names against [ZodiacSign.names].
  static bool isKnownSign(String signName) => ZodiacSign.names.contains(signName);

  static double _normalize(double degrees) {
    var value = degrees % 360;
    if (value < 0) {
      value += 360;
    }
    return value;
  }
}

/// Birth tithi + soonya result with elongation window.
class TithiSoonyaResolve {
  const TithiSoonyaResolve({
    required this.elongationDegrees,
    required this.tithiIndex,
    required this.tithiIndexInPaksha,
    required this.isShuklaPaksha,
    required this.tithiName,
    required this.tithiLabel,
    required this.startElongationDegrees,
    required this.endElongationDegrees,
    required this.soonyaSigns,
  });

  /// Moon − Sun at birth (0–360°).
  final double elongationDegrees;

  /// 0–29 across the full lunar month.
  final int tithiIndex;

  /// 0–14 within the paksha.
  final int tithiIndexInPaksha;

  final bool isShuklaPaksha;

  /// Bare name (Pratipada … Purnima).
  final String tithiName;

  /// e.g. `Shukla Dwadashi`.
  final String tithiLabel;

  /// Elongation where this tithi began (multiple of 12°).
  final double startElongationDegrees;

  /// Elongation where this tithi ends (next multiple of 12°).
  final double endElongationDegrees;

  /// விஷ சூன்ய ராசிகள் for this tithi.
  final List<String> soonyaSigns;
}
