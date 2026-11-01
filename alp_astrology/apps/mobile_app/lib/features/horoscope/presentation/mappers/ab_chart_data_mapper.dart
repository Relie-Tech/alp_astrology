import 'package:alp_engine/alp_engine.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../../engine/utils/navamsa.dart';
import '../../engine/utils/zodiac_sign.dart';
import '../models/chart_data.dart';
import '../models/chart_house.dart';
import '../models/chart_planet.dart';
import 'chart_data_mapper.dart';

/// South Indian rasi and navamsa chart for the AB tab — birth grahas + ALP + AB at event.
abstract final class AbChartDataMapper {
  static ChartData? fromHoroscopeResult({
    required HoroscopeResult result,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
    required AlpAbResult abResult,
    required bool isEnglish,
    ChartType type = ChartType.rasi,
  }) {
    final base = ChartDataMapper.fromHoroscopeResult(
      result,
      type: type,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
    );

    return _injectAbMarker(base, abResult.abLongitude, type: type);
  }

  static ChartData _injectAbMarker(
    ChartData chart,
    double abLongitude, {
    ChartType type = ChartType.rasi,
  }) {
    final abSignName = type == ChartType.navamsa
        ? Navamsa.resolveFromLongitude(abLongitude).signName
        : ZodiacSign.nameForLongitude(abLongitude);
    final abDegreeInSign = type == ChartType.navamsa
        ? (abLongitude % (30 / 9)) * 9
        : ZodiacSign.degreeInSign(abLongitude);

    final houses = <ChartHouse>[
      for (final house in chart.houses)
        if (house.signName == abSignName &&
            !house.planets.any((planet) => planet.name == 'AB'))
          ChartHouse(
            signNumber: house.signNumber,
            signName: house.signName,
            gridRow: house.gridRow,
            gridCol: house.gridCol,
            planets: [
              ...house.planets,
              ChartPlanet(
                name: 'AB',
                englishAbbreviation: 'AB',
                tamilAbbreviation: 'AB',
                degreeInSign: abDegreeInSign,
              ),
            ],
            isLagnaHouse: house.isLagnaHouse,
            bhavaNumber: house.bhavaNumber,
            highlightRed: house.highlightRed,
            highlightBlue: house.highlightBlue,
            highlightSoonya: house.highlightSoonya,
          )
        else
          house,
    ];

    return ChartData(
      type: chart.type,
      centerTitle: chart.centerTitle,
      centerTitleGradient: chart.centerTitleGradient,
      houses: houses,
    );
  }
}
