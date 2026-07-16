import 'package:alp_engine/alp_engine.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../../engine/models/planet_position_calculation_result.dart';
import '../../engine/models/rasi_chart.dart';
import '../../engine/utils/rasi_sign_lord.dart';
import '../../engine/utils/zodiac_sign.dart';
import '../models/chart_data.dart';
import 'rule_chart_support.dart';

/// Rule4 — bhavas 6/8/10/12 adhipathis at birth signs (red cells, white text).
abstract final class Rule4ChartDataMapper {
  static const Set<int> highlightedBhavas = {6, 8, 10, 12};

  static ChartData? fromHoroscopeResult({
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

    final lordPositions = _lordPositionsForBhavas(
      rasiChart: result.rasiChart,
      planetResult: result.planetResult,
      alpHouseNumber: alpHouseNumber,
      bhavas: highlightedBhavas,
    );

    final highlightSignNames =
        lordPositions.map((position) => position.signName).toSet();

    return RuleChartSupport.buildWithLordPositions(
      rasiChart: result.rasiChart,
      centerTitle: isEnglish ? 'Rule 4' : 'Rule 4',
      alpSignName: alpSignName,
      lordPositions: lordPositions,
      highlightSignNames: highlightSignNames,
    );
  }

  static List<PlanetPosition> _lordPositionsForBhavas({
    required RasiChart rasiChart,
    required PlanetPositionCalculationResult planetResult,
    required int alpHouseNumber,
    required Set<int> bhavas,
  }) {
    final seenLords = <String>{};
    final positions = <PlanetPosition>[];

    for (final bhava in bhavas) {
      final signName = RuleChartSupport.signForAlpBhava(
        rasiChart: rasiChart,
        alpHouseNumber: alpHouseNumber,
        bhavaNumber: bhava,
      );
      if (signName == null) {
        continue;
      }

      final lordName = RasiSignLord.planetForSign(signName);
      if (lordName == null || !seenLords.add(lordName)) {
        continue;
      }

      final position = RuleChartSupport.birthPosition(planetResult, lordName);
      if (position != null) {
        positions.add(position);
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
