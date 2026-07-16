import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/engine/utils/rasi_sign_lord.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/mappers/rule4_chart_data_mapper.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/mappers/rule_chart_support.dart';

import '../test_support/thiruvarur_ui_fixture.dart';

void main() {
  group('Rule4ChartDataMapper', () {
    test('highlights lord birth signs in red and shows adhipathis', () {
      final result = ThiruvarurUiFixture.horoscopeResult();
      final birthDetails = ThiruvarurUiFixture.birthDetails();
      final event = ThiruvarurUiFixture.eventMoment;

      final data = Rule4ChartDataMapper.fromHoroscopeResult(
        result: result,
        birthDetails: birthDetails,
        eventMoment: event,
        isEnglish: true,
      );

      expect(data, isNotNull);

      final alpBox = data!.houses.singleWhere((h) => h.bhavaNumber == 1);
      final alpHouseNumber = result.rasiChart.houses
          .firstWhere((h) => h.signName == alpBox.signName)
          .houseNumber;

      final expectedLords = <String>{
        for (final bhava in Rule4ChartDataMapper.highlightedBhavas)
          RasiSignLord.planetForSign(
            RuleChartSupport.signForAlpBhava(
              rasiChart: result.rasiChart,
              alpHouseNumber: alpHouseNumber,
              bhavaNumber: bhava,
            )!,
          )!,
      };

      final expectedSigns = {
        for (final lord in expectedLords)
          result.planetResult.positions
              .firstWhere((position) => position.planetName == lord)
              .signName,
      };

      final redBoxes = data.houses.where((house) => house.highlightRed);
      expect(redBoxes.map((house) => house.signName).toSet(), expectedSigns);

      final planetNames = {
        for (final house in data.houses)
          for (final planet in house.planets)
            planet.name,
      };

      expect(planetNames, containsAll(expectedLords));
      expect(planetNames, contains('ALP'));
    });
  });
}
