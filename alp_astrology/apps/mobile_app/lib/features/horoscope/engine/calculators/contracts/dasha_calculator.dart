import '../../models/birth_calculation_input.dart';
import '../../models/dasha_calculation_result.dart';
import '../../models/lagnam_calculation_result.dart';
import '../../models/nakshatra_calculation_result.dart';
import '../../models/planet_position_calculation_result.dart';

/// Contract for dasha calculation.
abstract class DashaCalculator {
  /// Calculates dasha periods using prior pipeline outputs.
  Future<DashaCalculationResult> calculate({
    required BirthCalculationInput input,
    required LagnamCalculationResult lagnam,
    required PlanetPositionCalculationResult planets,
    required NakshatraCalculationResult nakshatra,
  });
}
