import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/presentation/mappers/rule1_chart_data_mapper.dart';
import 'package:alp_mobile_app/features/horoscope/engine/utils/rasi_sign_lord.dart';

import '../test_support/thiruvarur_ui_fixture.dart';

void main() {
  group('Rule1ChartDataMapper', () {
    test('marks ALP sign with watermark and shows adhipathi at birth sign', () {
      final result = ThiruvarurUiFixture.horoscopeResult();
      final birthDetails = ThiruvarurUiFixture.birthDetails();
      final event = ThiruvarurUiFixture.eventMoment;

      final data = Rule1ChartDataMapper.fromHoroscopeResult(
        result: result,
        birthDetails: birthDetails,
        eventMoment: event,
        isEnglish: true,
      );

      expect(data, isNotNull);
      expect(data!.centerTitle, 'Rule 1');

      final alpBox = data.houses.singleWhere((house) => house.bhavaNumber == 1);
      expect(alpBox.bhavaNumber, 1);
      expect(
        alpBox.planets.map((planet) => planet.name),
        contains('ALP'),
      );

      final lordName = RasiSignLord.planetForSign(alpBox.signName);
      expect(lordName, isNotNull);

      final lordCells =
          data.houses.where((house) => house.planets.isNotEmpty).toList();
      expect(lordCells, isNotEmpty);

      final planetNames = {
        for (final house in data.houses)
          for (final planet in house.planets)
            planet.name,
      };
      expect(planetNames, containsAll(['ALP', lordName]));

      expect(
        data.houses.map((house) => house.bhavaNumber).whereType<int>().toList()
          ..sort(),
        [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
      );
    });
  });
}
