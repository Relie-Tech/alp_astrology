import '../../engine/models/planet_position_calculation_result.dart';
import '../../engine/models/rasi_chart.dart';
import '../../engine/utils/zodiac_sign.dart';
import '../models/chart_data.dart';
import '../models/chart_house.dart';
import '../models/chart_planet.dart';

/// Shared South Indian grid + chart assembly for Rule1 / Rule2 kattams.
abstract final class RuleChartSupport {
  static const Map<String, ({String en, String ta})> abbreviations = {
    'Sun': (en: 'Su', ta: 'சூ'),
    'Moon': (en: 'Mo', ta: 'சந்'),
    'Mars': (en: 'Ma', ta: 'செவ்'),
    'Mercury': (en: 'Me', ta: 'புத'),
    'Jupiter': (en: 'Ju', ta: 'குரு'),
    'Venus': (en: 'Ve', ta: 'சுக்'),
    'Saturn': (en: 'Sa', ta: 'சனி'),
    'Rahu': (en: 'Ra', ta: 'ராகு'),
    'Ketu': (en: 'Ke', ta: 'கேது'),
    'ALP': (en: 'ALP', ta: 'ALP'),
  };

  static const Map<String, ({int row, int col})> southIndianGrid = {
    'Meena': (row: 0, col: 0),
    'Mesha': (row: 0, col: 1),
    'Vrishabha': (row: 0, col: 2),
    'Mithuna': (row: 0, col: 3),
    'Kumbha': (row: 1, col: 0),
    'Karka': (row: 1, col: 3),
    'Makara': (row: 2, col: 0),
    'Simha': (row: 2, col: 3),
    'Dhanu': (row: 3, col: 0),
    'Vrischika': (row: 3, col: 1),
    'Tula': (row: 3, col: 2),
    'Kanya': (row: 3, col: 3),
  };

  static ChartData build({
    required RasiChart rasiChart,
    required String centerTitle,
    required String alpSignName,
    required String lordName,
    required PlanetPositionCalculationResult planetResult,
    PlanetPosition? lordPosition,
  }) {
    return buildWithLordPositions(
      rasiChart: rasiChart,
      centerTitle: centerTitle,
      alpSignName: alpSignName,
      lordPositions: lordPosition == null ? const [] : [lordPosition],
    );
  }

  static ChartData buildWithLordPositions({
    required RasiChart rasiChart,
    required String centerTitle,
    required String alpSignName,
    required List<PlanetPosition> lordPositions,
    Set<String> highlightSignNames = const {},
    bool redPlanetText = false,
  }) {
    final alpHouseNumber = _houseNumberForSign(rasiChart, alpSignName);

    final chartHouses = <ChartHouse>[];
    for (final house in rasiChart.houses) {
      final grid = southIndianGrid[house.signName];
      if (grid == null) {
        continue;
      }

      final bhavaNumber = _bhavaNumberFromAlp(
        houseNumber: house.houseNumber,
        alpHouseNumber: alpHouseNumber,
      );

      final planetsInHouse = <ChartPlanet>[
        for (final position in lordPositions)
          if (position.signName == house.signName)
            planetFromPosition(position, textRed: redPlanetText),
      ];

      if (house.signName == alpSignName &&
          !planetsInHouse.any((planet) => planet.name == 'ALP')) {
        planetsInHouse.insert(0, alpMarkerPlanet());
      }

      chartHouses.add(
        ChartHouse(
          signNumber: ZodiacSign.indexForName(house.signName) + 1,
          signName: house.signName,
          gridRow: grid.row,
          gridCol: grid.col,
          planets: planetsInHouse,
          bhavaNumber: bhavaNumber,
          highlightRed: highlightSignNames.contains(house.signName),
        ),
      );
    }

    return ChartData(
      type: ChartType.rasi,
      centerTitle: centerTitle,
      centerTitleGradient: true,
      houses: chartHouses,
    );
  }

  /// Sign name at [bhavaNumber] when ALP occupies [alpHouseNumber].
  static String? signForAlpBhava({
    required RasiChart rasiChart,
    required int alpHouseNumber,
    required int bhavaNumber,
  }) {
    final birthHouseNumber =
        ((alpHouseNumber - 1 + bhavaNumber - 1) % 12) + 1;
    for (final house in rasiChart.houses) {
      if (house.houseNumber == birthHouseNumber) {
        return house.signName;
      }
    }
    return null;
  }

  /// ALP bhava (1–12) for a fixed sign when ALP sits in [alpHouseNumber].
  static int? alpBhavaForSign({
    required RasiChart rasiChart,
    required int alpHouseNumber,
    required String signName,
  }) {
    final houseNumber = _houseNumberForSign(rasiChart, signName);
    if (houseNumber == null) {
      return null;
    }
    return _bhavaNumberFromAlp(
      houseNumber: houseNumber,
      alpHouseNumber: alpHouseNumber,
    );
  }

  /// ALP sign = bhava 1; count forward through the twelve whole-sign houses.
  static int? _bhavaNumberFromAlp({
    required int houseNumber,
    required int? alpHouseNumber,
  }) {
    if (alpHouseNumber == null) {
      return null;
    }
    return ((houseNumber - alpHouseNumber + 12) % 12) + 1;
  }

  static int? _houseNumberForSign(RasiChart rasiChart, String signName) {
    for (final house in rasiChart.houses) {
      if (house.signName == signName) {
        return house.houseNumber;
      }
    }
    return null;
  }

  static PlanetPosition? birthPosition(
    PlanetPositionCalculationResult planets,
    String planetName,
  ) {
    for (final position in planets.positions) {
      if (position.planetName == planetName) {
        return position;
      }
    }
    return null;
  }

  /// Rahu ↔ Ketu are always 180° apart at birth.
  static PlanetPosition? oppositeNodePosition(
    PlanetPositionCalculationResult planets,
    String planetName,
  ) {
    final oppositeName = switch (planetName) {
      'Rahu' => 'Ketu',
      'Ketu' => 'Rahu',
      _ => null,
    };
    if (oppositeName == null) {
      return null;
    }
    return birthPosition(planets, oppositeName);
  }

  /// Birth positions for [lordNames]; Rahu/Ketu lords include the opposite node.
  static List<PlanetPosition> lordPositionsAtBirth({
    required PlanetPositionCalculationResult planetResult,
    required List<String> lordNames,
  }) {
    final seen = <String>{};
    final positions = <PlanetPosition>[];

    void addLord(String lordName) {
      if (!seen.add(lordName)) {
        return;
      }
      final position = birthPosition(planetResult, lordName);
      if (position != null) {
        positions.add(position);
      }
    }

    for (final lordName in lordNames) {
      addLord(lordName);
      if (lordName == 'Rahu' || lordName == 'Ketu') {
        final opposite = oppositeNodePosition(planetResult, lordName);
        if (opposite != null) {
          addLord(opposite.planetName);
        }
      }
    }

    return positions;
  }

  static ChartPlanet alpMarkerPlanet() {
    return const ChartPlanet(
      name: 'ALP',
      englishAbbreviation: 'ALP',
      tamilAbbreviation: 'ALP',
    );
  }

  static ChartPlanet planetFromPosition(
    PlanetPosition position, {
    bool textRed = false,
  }) {
    final abbrev = abbreviations[position.planetName] ??
        (en: position.planetName, ta: position.planetName);

    return ChartPlanet(
      name: position.planetName,
      englishAbbreviation: abbrev.en,
      tamilAbbreviation: abbrev.ta,
      isRetrograde: position.isRetrograde,
      degreeInSign: position.degree,
      textRed: textRed,
      signName: position.signName,
    );
  }
}
