import '../../models/lagnam_calculation_result.dart';
import '../../models/navamsa_calculation_result.dart';
import '../../models/navamsa_position.dart';
import '../../models/planet_position_calculation_result.dart';
import '../../utils/navamsa.dart';
import '../contracts/navamsa_calculator.dart';

/// Production Navamsa calculator from sidereal longitudes.
class NavamsaCalculatorImpl implements NavamsaCalculator {
  /// Creates [NavamsaCalculatorImpl].
  const NavamsaCalculatorImpl();

  static const List<String> _planetOrder = <String>[
    'Sun',
    'Moon',
    'Mars',
    'Mercury',
    'Jupiter',
    'Venus',
    'Saturn',
    'Rahu',
    'Ketu',
  ];

  @override
  Future<NavamsaCalculationResult> calculate({
    required LagnamCalculationResult lagnam,
    required PlanetPositionCalculationResult planets,
  }) async {
    final positions = <NavamsaPosition>[];

    for (final planetName in _planetOrder) {
      final planet = planets.positions.firstWhere(
        (entry) => entry.planetName == planetName,
        orElse: () => throw StateError('$planetName position is required for Navamsa.'),
      );
      final longitude = planet.longitude;
      if (longitude == null) {
        throw ArgumentError('$planetName longitude is required for Navamsa.');
      }
      positions.add(_toNavamsaPosition(planetName, longitude));
    }

    final lagnaLongitude = lagnam.longitude;
    if (lagnaLongitude == null) {
      throw ArgumentError('Lagna longitude is required for Navamsa.');
    }
    positions.add(_toNavamsaPosition('Lagna', lagnaLongitude));

    return NavamsaCalculationResult(positions: positions);
  }

  static NavamsaPosition _toNavamsaPosition(String bodyName, double longitude) {
    final navamsa = Navamsa.resolveFromLongitude(longitude);
    return NavamsaPosition(
      bodyName: bodyName,
      signName: navamsa.signName,
      signNumber: navamsa.signNumber,
    );
  }
}
