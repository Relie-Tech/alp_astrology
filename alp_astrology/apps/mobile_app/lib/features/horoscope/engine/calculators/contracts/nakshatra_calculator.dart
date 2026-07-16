import '../../models/birth_calculation_input.dart';
import '../../models/lagnam_calculation_result.dart';
import '../../models/nakshatra_calculation_result.dart';
import '../../models/planet_position_calculation_result.dart';

/// Contract for nakshatra calculation.
abstract class NakshatraCalculator {
  /// Calculates nakshatra using prior pipeline outputs.
  Future<NakshatraCalculationResult> calculate({
    required BirthCalculationInput input,
    required LagnamCalculationResult lagnam,
    required PlanetPositionCalculationResult planets,
  });
}
