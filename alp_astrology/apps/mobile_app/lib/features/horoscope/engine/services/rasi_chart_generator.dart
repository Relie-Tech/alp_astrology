import '../models/lagnam_calculation_result.dart';
import '../models/planet_position_calculation_result.dart';
import '../models/rasi_chart.dart';
import '../models/rasi_house.dart';
import '../utils/zodiac_sign.dart';

/// Builds a whole-sign rasi chart from lagna and planetary positions.
class RasiChartGenerator {
  /// Creates [RasiChartGenerator].
  const RasiChartGenerator();

  /// Generates a [RasiChart] using lagna and sidereal planet signs.
  RasiChart generate({
    required LagnamCalculationResult lagnam,
    required PlanetPositionCalculationResult planets,
  }) {
    final lagnaSignIndex = ZodiacSign.indexForName(lagnam.signName);
    final houses = List<RasiHouse>.generate(12, (index) {
      return RasiHouse(
        houseNumber: index + 1,
        signName: ZodiacSign.signAtOffset(lagnaSignIndex, index),
      );
    });

    final occupantsByHouse = List<List<String>>.generate(12, (_) => <String>[]);
    occupantsByHouse[0].add('Lagna');

    for (final planet in planets.positions) {
      final houseIndex = houses.indexWhere(
        (house) => house.signName == planet.signName,
      );
      if (houseIndex < 0) {
        continue;
      }

      final isNode = planet.planetName == 'Rahu' || planet.planetName == 'Ketu';
      final label = (planet.isRetrograde && !isNode)
          ? '${planet.planetName} (R)'
          : planet.planetName;
      occupantsByHouse[houseIndex].add(label);
    }

    final chartHouses = <RasiHouse>[
      for (var index = 0; index < houses.length; index++)
        houses[index].withOccupants(
          List<String>.unmodifiable(occupantsByHouse[index]),
        ),
    ];

    return RasiChart(
      houses: chartHouses,
      lagnaHouseNumber: 1,
    );
  }
}
