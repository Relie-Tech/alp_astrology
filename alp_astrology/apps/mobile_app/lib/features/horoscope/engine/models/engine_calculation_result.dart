import '../models/dasha_calculation_result.dart';
import '../models/horoscope_calculation_output.dart';
import '../models/lagnam_calculation_result.dart';
import '../models/nakshatra_calculation_result.dart';
import '../models/navamsa_calculation_result.dart';
import '../models/navamsa_chart.dart';
import '../models/planet_position_calculation_result.dart';
import '../models/rasi_chart.dart';

/// Neutral calculation output returned by an [AstrologyEngine].
class EngineCalculationResult {
  /// Creates [EngineCalculationResult].
  const EngineCalculationResult({
    required this.output,
  });

  /// Structured pipeline output.
  final HoroscopeCalculationOutput output;

  /// Ascendant sign label.
  String get lagnam => output.lagnam.signName;

  /// Birth star label.
  String get nakshatra => output.nakshatra.name;

  /// Lagnam stage result.
  LagnamCalculationResult get lagnamResult => output.lagnam;

  /// Planet stage result.
  PlanetPositionCalculationResult get planetResult => output.planets;

  /// Rasi chart stage result.
  RasiChart get rasiChart => output.rasiChart;

  /// Navamsa stage result.
  NavamsaCalculationResult get navamsaResult => output.navamsa;

  /// Navamsa chart stage result.
  NavamsaChart get navamsaChart => output.navamsaChart;

  /// Nakshatra stage result.
  NakshatraCalculationResult get nakshatraResult => output.nakshatra;

  /// Dasha stage result.
  DashaCalculationResult get dashaResult => output.dasha;

  /// Sidereal Mandi longitude.
  double? get mandiLongitude => output.mandiLongitude;
}
