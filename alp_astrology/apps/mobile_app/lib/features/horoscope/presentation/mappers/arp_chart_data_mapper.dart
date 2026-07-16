import 'package:alp_engine/alp_engine.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../../engine/utils/zodiac_sign.dart';
import '../models/chart_data.dart';
import '../models/chart_house.dart';
import '../models/chart_planet.dart';
import 'chart_data_mapper.dart';

/// South Indian rasi chart for the ARP tab — birth grahas + ALP + ARP at event.
abstract final class ArpChartDataMapper {
  static ChartData? fromHoroscopeResult({
    required HoroscopeResult result,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
    required AlpArpResult arpResult,
    required bool isEnglish,
  }) {
    final base = ChartDataMapper.fromHoroscopeResult(
      result,
      type: ChartType.rasi,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
    );

    return _injectArpMarker(base, arpResult.arpLongitude);
  }

  static ChartData _injectArpMarker(ChartData chart, double arpLongitude) {
    final arpSignName = ZodiacSign.nameForLongitude(arpLongitude);
    final arpDegreeInSign = ZodiacSign.degreeInSign(arpLongitude);

    final houses = <ChartHouse>[
      for (final house in chart.houses)
        if (house.signName == arpSignName &&
            !house.planets.any((planet) => planet.name == 'ARP'))
          ChartHouse(
            signNumber: house.signNumber,
            signName: house.signName,
            gridRow: house.gridRow,
            gridCol: house.gridCol,
            planets: [
              ...house.planets,
              ChartPlanet(
                name: 'ARP',
                englishAbbreviation: 'ARP',
                tamilAbbreviation: 'ARP',
                degreeInSign: arpDegreeInSign,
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
