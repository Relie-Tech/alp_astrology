import '../../models/birth_calculation_input.dart';
import '../../models/lagnam_calculation_result.dart';
import '../../models/planet_position_calculation_result.dart';

/// Contract for planetary position calculation.
abstract class PlanetPositionCalculator {
  /// Calculates planet positions using birth input and lagnam context.
  Future<PlanetPositionCalculationResult> calculate({
    required BirthCalculationInput input,
    required LagnamCalculationResult lagnam,
  });
}
