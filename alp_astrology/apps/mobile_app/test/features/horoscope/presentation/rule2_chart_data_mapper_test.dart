import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/engine/utils/nakshatra_lord.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/mappers/rule2_chart_data_mapper.dart';

import '../test_support/thiruvarur_ui_fixture.dart';

void main() {
  group('Rule2ChartDataMapper', () {
    test('shows nakshatra pulli adhipathi at birth sign with bhava numbers', () {
      final result = ThiruvarurUiFixture.horoscopeResult();
      final birthDetails = ThiruvarurUiFixture.birthDetails();
      final event = ThiruvarurUiFixture.eventMoment;

      final data = Rule2ChartDataMapper.fromHoroscopeResult(
        result: result,
        birthDetails: birthDetails,
        eventMoment: event,
        isEnglish: true,
      );

      expect(data, isNotNull);
      expect(data!.centerTitle, 'Rule 2');

      final alpBox = data.houses.singleWhere((house) => house.bhavaNumber == 1);
      expect(alpBox.bhavaNumber, 1);
      expect(
        alpBox.planets.map((planet) => planet.name),
        contains('ALP'),
      );

      final alpLongitude = AlpProgressionService.alpLongitudeAt(
        birthLagnaLongitude: result.lagnamResult.longitude!,
        birthDateTime: birthDetails.dateTimeOfBirth,
        moment: event,
      );
      final nakshatraLord = NakshatraLord.planetAtLongitude(alpLongitude);
      final expectedLords = <String>{nakshatraLord};
      if (nakshatraLord == 'Rahu' || nakshatraLord == 'Ketu') {
        expectedLords.add(nakshatraLord == 'Rahu' ? 'Ketu' : 'Rahu');
      }

      final planetNames = {
        for (final house in data.houses)
          for (final planet in house.planets)
            planet.name,
      };
      expect(planetNames, contains('ALP'));
      expect(planetNames, containsAll(expectedLords));
      expect(planetNames.length, expectedLords.length + 1);

      expect(
        data.houses.map((house) => house.bhavaNumber).whereType<int>().toList()
          ..sort(),
        [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
      );
    });
  });
}
