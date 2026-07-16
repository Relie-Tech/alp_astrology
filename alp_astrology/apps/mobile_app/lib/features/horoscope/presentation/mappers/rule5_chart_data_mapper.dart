import 'package:alp_engine/alp_engine.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../../engine/models/planet_position_calculation_result.dart';
import '../../engine/models/rasi_chart.dart';
import '../../engine/utils/rasi_sign_lord.dart';
import '../../engine/utils/zodiac_sign.dart';
import '../models/rule5_chart_output.dart';
import 'rule_chart_support.dart';

/// Rule5 — planets in ALP bhavas 6/8/10/12; adhipathyam summary below chart.
abstract final class Rule5ChartDataMapper {
  static const Set<int> highlightedBhavas = {6, 8, 10, 12};

  /// Shadow planets have no sign adhipathyam — omitted from the summary panel.
  static const Set<String> _summaryExcludedPlanets = {'Rahu', 'Ketu'};

  static Rule5ChartOutput? fromHoroscopeResult({
    required HoroscopeResult result,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
    required bool isEnglish,
  }) {
    final alpLongitude = _alpLongitude(result, birthDetails, eventMoment);
    if (alpLongitude == null) {
      return null;
    }

    final alpSignName = ZodiacSign.nameForLongitude(alpLongitude);
    final alpHouseNumber = _alpHouseNumber(result.rasiChart, alpSignName);
    if (alpHouseNumber == null) {
      return null;
    }

    final summaries = _summariesForBhavas(
      rasiChart: result.rasiChart,
      planetResult: result.planetResult,
      alpHouseNumber: alpHouseNumber,
      bhavas: highlightedBhavas,
    );

    final planetsInBhavas = _planetsInBhavas(
      rasiChart: result.rasiChart,
      planetResult: result.planetResult,
      alpHouseNumber: alpHouseNumber,
      bhavas: highlightedBhavas,
    );

    final chartData = RuleChartSupport.buildWithLordPositions(
      rasiChart: result.rasiChart,
      centerTitle: isEnglish ? 'Rule 5' : 'Rule 5',
      alpSignName: alpSignName,
      lordPositions: planetsInBhavas,
      redPlanetText: true,
    );

    return Rule5ChartOutput(
      chartData: chartData,
      summaries: summaries,
    );
  }

  static List<Rule5BhavaPlanetSummary> _summariesForBhavas({
    required RasiChart rasiChart,
    required PlanetPositionCalculationResult planetResult,
    required int alpHouseNumber,
    required Set<int> bhavas,
  }) {
    final summaries = <Rule5BhavaPlanetSummary>[];
    final sortedBhavas = bhavas.toList()..sort();

    for (final bhava in sortedBhavas) {
      final signName = RuleChartSupport.signForAlpBhava(
        rasiChart: rasiChart,
        alpHouseNumber: alpHouseNumber,
        bhavaNumber: bhava,
      );
      if (signName == null) {
        continue;
      }

      final planetsInSign = planetResult.positions
          .where((position) => position.signName == signName)
          .where((position) => !_summaryExcludedPlanets.contains(position.planetName))
          .toList();

      if (planetsInSign.isEmpty) {
        continue;
      }

      for (final position in planetsInSign) {
        final adhipathyBhavas = _adhipathyBhavasForPlanet(
          planetName: position.planetName,
          rasiChart: rasiChart,
          alpHouseNumber: alpHouseNumber,
        );
        if (adhipathyBhavas.isEmpty) {
          continue;
        }

        summaries.add(
          Rule5BhavaPlanetSummary(
            bhavaNumber: bhava,
            planetName: position.planetName,
            adhipathyBhavas: adhipathyBhavas,
            isRetrograde: position.isRetrograde,
          ),
        );
      }
    }

    return summaries;
  }

  static List<int> _adhipathyBhavasForPlanet({
    required String planetName,
    required RasiChart rasiChart,
    required int alpHouseNumber,
  }) {
    final ruledSigns = RasiSignLord.signsForPlanet(planetName);
    if (ruledSigns.isEmpty) {
      return const [];
    }

    final bhavas = <int>[];
    for (final signName in ruledSigns) {
      final bhava = RuleChartSupport.alpBhavaForSign(
        rasiChart: rasiChart,
        alpHouseNumber: alpHouseNumber,
        signName: signName,
      );
      if (bhava != null) {
        bhavas.add(bhava);
      }
    }

    bhavas.sort();
    return bhavas;
  }

  static List<PlanetPosition> _planetsInBhavas({
    required RasiChart rasiChart,
    required PlanetPositionCalculationResult planetResult,
    required int alpHouseNumber,
    required Set<int> bhavas,
  }) {
    final positions = <PlanetPosition>[];
    final included = <String>{};

    void addPosition(PlanetPosition position) {
      if (included.add(position.planetName)) {
        positions.add(position);
      }
    }

    for (final bhava in bhavas) {
      final signName = RuleChartSupport.signForAlpBhava(
        rasiChart: rasiChart,
        alpHouseNumber: alpHouseNumber,
        bhavaNumber: bhava,
      );
      if (signName == null) {
        continue;
      }

      for (final position in planetResult.positions) {
        if (position.signName == signName) {
          addPosition(position);
        }
      }
    }

    // Rahu/Ketu in 6/8/10/12 → always show the opposite node too,
    // even when it falls outside those bhavas (e.g. Ketu in 8, Rahu in 2).
    for (final position in List<PlanetPosition>.from(positions)) {
      if (position.planetName != 'Rahu' && position.planetName != 'Ketu') {
        continue;
      }
      final opposite = RuleChartSupport.oppositeNodePosition(
        planetResult,
        position.planetName,
      );
      if (opposite != null) {
        addPosition(opposite);
      }
    }

    return positions;
  }

  static int? _alpHouseNumber(RasiChart rasiChart, String alpSignName) {
    for (final house in rasiChart.houses) {
      if (house.signName == alpSignName) {
        return house.houseNumber;
      }
    }
    return null;
  }

  static double? _alpLongitude(
    HoroscopeResult result,
    BirthDetails birthDetails,
    DateTime eventMoment,
  ) {
    final birthLagnaLongitude = result.lagnamResult.longitude;
    if (birthLagnaLongitude == null) {
      return null;
    }

    return AlpProgressionService.alpLongitudeAt(
      birthLagnaLongitude: birthLagnaLongitude,
      birthDateTime: birthDetails.dateTimeOfBirth,
      moment: eventMoment,
    );
  }
}
