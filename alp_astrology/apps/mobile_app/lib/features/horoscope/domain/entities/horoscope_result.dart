import '../../engine/models/dasha_calculation_result.dart';
import '../../engine/models/lagnam_calculation_result.dart';
import '../../engine/models/nakshatra_calculation_result.dart';
import '../../engine/models/navamsa_calculation_result.dart';
import '../../engine/models/navamsa_chart.dart';
import '../../engine/models/planet_position_calculation_result.dart';
import '../../engine/models/rasi_chart.dart';

/// Horoscope calculation output for UI presentation.
class HoroscopeResult {
  /// Creates [HoroscopeResult].
  const HoroscopeResult({
    required this.clientName,
    required this.dateOfBirth,
    required this.birthPlace,
    required this.lagnam,
    required this.nakshatra,
    required this.lagnamResult,
    required this.planetResult,
    required this.rasiChart,
    required this.navamsaResult,
    required this.navamsaChart,
    required this.nakshatraResult,
    required this.dashaResult,
    this.mandiLongitude,
  });

  /// Client display name.
  final String clientName;

  /// Date of birth.
  final DateTime dateOfBirth;

  /// Formatted birth place.
  final String birthPlace;

  /// Ascendant sign label.
  final String lagnam;

  /// Birth star label.
  final String nakshatra;

  /// Structured lagnam output.
  final LagnamCalculationResult lagnamResult;

  /// Structured planet output.
  final PlanetPositionCalculationResult planetResult;

  /// Whole-sign rasi chart.
  final RasiChart rasiChart;

  /// Structured Navamsa output.
  final NavamsaCalculationResult navamsaResult;

  /// Whole-sign Navamsa chart.
  final NavamsaChart navamsaChart;

  /// Structured nakshatra output.
  final NakshatraCalculationResult nakshatraResult;

  /// Structured dasha output.
  final DashaCalculationResult dashaResult;

  /// Sidereal longitude of Mandi (மாந்தி) in degrees ([0°, 360°)).
  final double? mandiLongitude;

  /// Ascendant degree within lagna sign.
  double? get ascendantDegree => lagnamResult.degree;

  /// Ascendant rasi.
  String get ascendantRasi => lagnamResult.ascendantRasi;

  /// Lagnam name.
  String get lagnamName => lagnamResult.lagnamName;

  /// Nakshatra pada (1-4).
  int? get nakshatraPada => nakshatraResult.pada;

  /// Formatted nakshatra label with pada when available.
  String get nakshatraLabel {
    final pada = nakshatraPada;
    if (pada == null) {
      return nakshatra;
    }
    return '$nakshatra - Pada $pada';
  }

  /// Current Vimshottari mahadasha lord.
  String get currentMahadashaLord => dashaResult.currentMahadasha.lord;

  /// Current Vimshottari antardasha path (`Mahadasha/Antardasha`).
  String get currentAntardashaLabel => dashaResult.currentAntardasha.pathLabel;

  /// Current Vimshottari pratyantardasha path.
  String get currentPratyantardashaLabel =>
      dashaResult.currentPratyantardasha.pathLabel;

  /// Current Vimshottari sookshma path.
  String get currentSookshmadashaLabel =>
      dashaResult.currentSookshmadasha.pathLabel;

  /// Current Vimshottari prana path.
  String get currentPranadashaLabel => dashaResult.currentPranadasha.pathLabel;

  /// Balance remaining in the current mahadasha.
  String get dashaBalanceRemainingLabel => dashaResult.balanceRemaining.label;

  /// Vimshottari mahadasha summary lines.
  List<String> get dashaSummaryLines => dashaResult.summaryLines;
}
