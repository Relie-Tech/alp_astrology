import '../../models/lagnam_calculation_result.dart';
import '../../models/navamsa_calculation_result.dart';
import '../../models/planet_position_calculation_result.dart';

/// Contract for Navamsa (D9) calculation.
abstract class NavamsaCalculator {
  /// Calculates Navamsa signs from sidereal longitudes.
  Future<NavamsaCalculationResult> calculate({
    required LagnamCalculationResult lagnam,
    required PlanetPositionCalculationResult planets,
  });
}
