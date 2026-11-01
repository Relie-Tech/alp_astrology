import '../models/dasha_calculation_result.dart';
import '../models/lagnam_calculation_result.dart';
import '../models/nakshatra_calculation_result.dart';
import '../models/navamsa_calculation_result.dart';
import '../models/navamsa_chart.dart';
import '../models/planet_position_calculation_result.dart';
import '../models/rasi_chart.dart';
import '../models/engine_calculation_request.dart';

/// Accumulated output from the horoscope calculation pipeline.
class HoroscopeCalculationOutput {
  /// Creates [HoroscopeCalculationOutput].
  const HoroscopeCalculationOutput({
    required this.request,
    required this.lagnam,
    required this.planets,
    required this.rasiChart,
    required this.navamsa,
    required this.navamsaChart,
    required this.nakshatra,
    required this.dasha,
    this.mandiLongitude,
  });

  /// Source request.
  final EngineCalculationRequest request;

  /// Lagnam stage output.
  final LagnamCalculationResult lagnam;

  /// Planet position stage output.
  final PlanetPositionCalculationResult planets;

  /// Rasi chart stage output.
  final RasiChart rasiChart;

  /// Navamsa stage output.
  final NavamsaCalculationResult navamsa;

  /// Whole-sign Navamsa chart.
  final NavamsaChart navamsaChart;

  /// Nakshatra stage output.
  final NakshatraCalculationResult nakshatra;

  /// Dasha stage output.
  final DashaCalculationResult dasha;

  /// Sidereal longitude of Mandi (மாந்தி) in degrees ([0°, 360°)).
  final double? mandiLongitude;
}
