import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/engine/utils/nakshatra_lord.dart';
import 'package:alp_mobile_app/features/horoscope/engine/utils/rasi_sign_lord.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/mappers/rule3_chart_data_mapper.dart';

import '../test_support/thiruvarur_ui_fixture.dart';

void main() {
  group('Rule3ChartDataMapper', () {
    test('shows rasi and nakshatra adhipathis at birth signs', () {
      final result = ThiruvarurUiFixture.horoscopeResult();
      final birthDetails = ThiruvarurUiFixture.birthDetails();
      final event = ThiruvarurUiFixture.eventMoment;

      final data = Rule3ChartDataMapper.fromHoroscopeResult(
        result: result,
        birthDetails: birthDetails,
        eventMoment: event,
        isEnglish: true,
      );

      expect(data, isNotNull);
      expect(data!.centerTitle, 'Rule 3');

      final alpBox = data.houses.singleWhere((h) => h.bhavaNumber == 1);
      final alpLongitude = AlpProgressionService.alpLongitudeAt(
        birthLagnaLongitude: result.lagnamResult.longitude!,
        birthDateTime: birthDetails.dateTimeOfBirth,
        moment: event,
      );
      final rasiLord = RasiSignLord.planetForSign(alpBox.signName)!;
      final nakshatraLord = NakshatraLord.planetAtLongitude(alpLongitude);

      final planetNames = {
        for (final house in data.houses)
          for (final planet in house.planets)
            planet.name,
      };

      final expectedLords = <String>{rasiLord, nakshatraLord};
      if (nakshatraLord == 'Rahu' || nakshatraLord == 'Ketu') {
        expectedLords.add(nakshatraLord == 'Rahu' ? 'Ketu' : 'Rahu');
      }

      expect(planetNames, contains('ALP'));
      expect(planetNames, containsAll(expectedLords));
      expect(planetNames.length, expectedLords.length + 1);
      expect(
        data.houses.map((h) => h.bhavaNumber).whereType<int>().toList()..sort(),
        [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
      );
    });
  });
}
