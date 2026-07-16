import 'package:alp_domain/alp_domain.dart';

import '../contracts/planet_calculator.dart';

/// Placeholder implementation for planet calculator.
class PlanetCalculatorPlaceholder implements PlanetCalculator {
  /// Creates [PlanetCalculatorPlaceholder].
  const PlanetCalculatorPlaceholder();

  @override
  Future<List<PlanetPosition>> calculatePlanets(BirthDetails birthDetails) {
    throw UnimplementedError('Planet formula is not implemented yet.');
  }
}

