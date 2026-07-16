import '../../models/birth_calculation_input.dart';
import '../../models/lagnam_calculation_result.dart';

/// Contract for lagnam (ascendant) calculation.
abstract class LagnamCalculator {
  /// Calculates lagnam for [input].
  Future<LagnamCalculationResult> calculate(BirthCalculationInput input);
}
