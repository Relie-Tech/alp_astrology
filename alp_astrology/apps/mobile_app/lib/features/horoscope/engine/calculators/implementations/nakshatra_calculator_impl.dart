import '../../models/birth_calculation_input.dart';
import '../../models/lagnam_calculation_result.dart';
import '../../models/nakshatra_calculation_result.dart';
import '../../models/planet_position_calculation_result.dart';
import '../../utils/nakshatra.dart';
import '../contracts/nakshatra_calculator.dart';

/// Production nakshatra calculator derived from sidereal Moon longitude.
class NakshatraCalculatorImpl implements NakshatraCalculator {
  /// Creates [NakshatraCalculatorImpl].
  const NakshatraCalculatorImpl();

  @override
  Future<NakshatraCalculationResult> calculate({
    required BirthCalculationInput input,
    required LagnamCalculationResult lagnam,
    required PlanetPositionCalculationResult planets,
  }) async {
    final moon = planets.positions.firstWhere(
      (planet) => planet.planetName == 'Moon',
      orElse: () => throw StateError('Moon position is required for nakshatra.'),
    );

    final moonLongitude = moon.longitude;
    if (moonLongitude == null) {
      throw ArgumentError('Moon longitude is required for nakshatra calculation.');
    }

    final nakshatra = Nakshatra.resolveFromMoonLongitude(moonLongitude);
    return NakshatraCalculationResult(
      name: nakshatra.name,
      pada: nakshatra.pada,
    );
  }
}
