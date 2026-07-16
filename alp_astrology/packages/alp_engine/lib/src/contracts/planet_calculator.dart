import 'package:alp_domain/alp_domain.dart';

/// Contract for planetary position calculation.
abstract class PlanetCalculator {
  /// Calculates planet positions for the given birth details.
  Future<List<PlanetPosition>> calculatePlanets(BirthDetails birthDetails);
}

