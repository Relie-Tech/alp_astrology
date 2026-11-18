import '../models/navamsa_calculation_result.dart';
import '../models/navamsa_chart.dart';
import '../models/planet_position_calculation_result.dart';
import '../models/rasi_house.dart';
import '../utils/zodiac_sign.dart';

/// Builds a whole-sign Navamsa (D9) chart from Navamsa positions.
class NavamsaChartGenerator {
  /// Creates [NavamsaChartGenerator].
  const NavamsaChartGenerator();

  /// Generates a [NavamsaChart] using Navamsa lagna and body placements.
  NavamsaChart generate({
    required NavamsaCalculationResult navamsa,
    PlanetPositionCalculationResult? planets,
  }) {
    final lagnaNavamsa = navamsa.positions.firstWhere(
      (position) => position.bodyName == 'Lagna',
      orElse: () => throw ArgumentError(
        'Lagna Navamsa position is required for Navamsa chart.',
      ),
    );

    final lagnaSignIndex = ZodiacSign.indexForName(lagnaNavamsa.signName);
    final houses = List<RasiHouse>.generate(12, (index) {
      return RasiHouse(
        houseNumber: index + 1,
        signName: ZodiacSign.signAtOffset(lagnaSignIndex, index),
      );
    });

    final retrogradeByPlanet = <String, bool>{
      for (final planet in planets?.positions ?? const <PlanetPosition>[])
        planet.planetName: planet.isRetrograde,
    };

    final occupantsByHouse = List<List<String>>.generate(12, (_) => <String>[]);
    occupantsByHouse[0].add('Lagna');

    for (final position in navamsa.positions) {
      if (position.bodyName == 'Lagna') {
        continue;
      }

      final houseIndex = houses.indexWhere(
        (house) => house.signName == position.signName,
      );
      if (houseIndex < 0) {
        continue;
      }

      final isNode = position.bodyName == 'Rahu' || position.bodyName == 'Ketu';
      final isRetrograde = (retrogradeByPlanet[position.bodyName] ?? false) && !isNode;
      final label = isRetrograde
          ? '${position.bodyName} (R)'
          : position.bodyName;
      occupantsByHouse[houseIndex].add(label);
    }

    final chartHouses = <RasiHouse>[
      for (var index = 0; index < houses.length; index++)
        houses[index].withOccupants(
          List<String>.unmodifiable(occupantsByHouse[index]),
        ),
    ];

    return NavamsaChart(
      houses: chartHouses,
      lagnaHouseNumber: 1,
    );
  }
}
