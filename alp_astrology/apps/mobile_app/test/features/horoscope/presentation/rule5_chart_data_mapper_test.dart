import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/engine/utils/rasi_sign_lord.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/mappers/rule5_chart_data_mapper.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/mappers/rule_chart_support.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/models/rule5_chart_output.dart';

import '../test_support/thiruvarur_ui_fixture.dart';

void main() {
  group('Rule5ChartDataMapper', () {
    test('shows planets in bhavas 6/8/10/12 with red planet text', () {
      final result = ThiruvarurUiFixture.horoscopeResult();
      final birthDetails = ThiruvarurUiFixture.birthDetails();
      final event = ThiruvarurUiFixture.eventMoment;

      final output = Rule5ChartDataMapper.fromHoroscopeResult(
        result: result,
        birthDetails: birthDetails,
        eventMoment: event,
        isEnglish: true,
      );

      expect(output, isNotNull);

      final data = output!.chartData;
      final alpBox = data.houses.singleWhere((h) => h.bhavaNumber == 1);
      final alpHouseNumber = result.rasiChart.houses
          .firstWhere((h) => h.signName == alpBox.signName)
          .houseNumber;

      final expectedPlanets = <String>{};
      for (final bhava in Rule5ChartDataMapper.highlightedBhavas) {
        final bhavaSign = RuleChartSupport.signForAlpBhava(
          rasiChart: result.rasiChart,
          alpHouseNumber: alpHouseNumber,
          bhavaNumber: bhava,
        )!;
        for (final position in result.planetResult.positions) {
          if (position.signName == bhavaSign) {
            expectedPlanets.add(position.planetName);
            if (position.planetName == 'Rahu' ||
                position.planetName == 'Ketu') {
              final opposite =
                  position.planetName == 'Rahu' ? 'Ketu' : 'Rahu';
              expectedPlanets.add(opposite);
            }
          }
        }
      }

      expect(data.houses.where((house) => house.highlightRed), isEmpty);

      final planetNames = {
        for (final house in data.houses)
          for (final planet in house.planets)
            if (planet.name != 'ALP') planet.name,
      };

      expect(planetNames, expectedPlanets);

      for (final house in data.houses) {
        for (final planet in house.planets) {
          if (planet.name == 'ALP') {
            expect(planet.textRed, isFalse);
          } else {
            expect(planet.textRed, isTrue);
          }
        }
      }
    });

    test('shows opposite node when only one shadow planet is in 6/8/10/12', () {
      final result = ThiruvarurUiFixture.horoscopeResult();
      final birthDetails = ThiruvarurUiFixture.birthDetails();
      final event = ThiruvarurUiFixture.eventMoment;

      final output = Rule5ChartDataMapper.fromHoroscopeResult(
        result: result,
        birthDetails: birthDetails,
        eventMoment: event,
        isEnglish: true,
      );

      expect(output, isNotNull);

      final alpSignName = output!.chartData.houses
          .singleWhere((h) => h.bhavaNumber == 1)
          .signName;
      final alpHouseNumber = result.rasiChart.houses
          .firstWhere((h) => h.signName == alpSignName)
          .houseNumber;

      final ketuBhava = RuleChartSupport.alpBhavaForSign(
        rasiChart: result.rasiChart,
        alpHouseNumber: alpHouseNumber,
        signName: 'Vrishabha',
      );
      final rahuBhava = RuleChartSupport.alpBhavaForSign(
        rasiChart: result.rasiChart,
        alpHouseNumber: alpHouseNumber,
        signName: 'Mithuna',
      );

      expect(
        Rule5ChartDataMapper.highlightedBhavas.contains(ketuBhava) ||
            Rule5ChartDataMapper.highlightedBhavas.contains(rahuBhava),
        isTrue,
      );

      final planetNames = {
        for (final house in output.chartData.houses)
          for (final planet in house.planets)
            planet.name,
      };

      if (Rule5ChartDataMapper.highlightedBhavas.contains(rahuBhava)) {
        expect(planetNames, containsAll(['Rahu', 'Ketu']));
      }
      if (Rule5ChartDataMapper.highlightedBhavas.contains(ketuBhava)) {
        expect(planetNames, containsAll(['Rahu', 'Ketu']));
      }
    });

    test('ALP marker appears in bhava 1 box', () {
      final result = ThiruvarurUiFixture.horoscopeResult();
      final birthDetails = ThiruvarurUiFixture.birthDetails();
      final event = ThiruvarurUiFixture.eventMoment;

      final output = Rule5ChartDataMapper.fromHoroscopeResult(
        result: result,
        birthDetails: birthDetails,
        eventMoment: event,
        isEnglish: true,
      );

      final alpBox =
          output!.chartData.houses.singleWhere((h) => h.bhavaNumber == 1);
      expect(
        alpBox.planets.map((planet) => planet.name),
        contains('ALP'),
      );
    });

    test('summary lines match planets in each highlighted bhava', () {
      final result = ThiruvarurUiFixture.horoscopeResult();
      final birthDetails = ThiruvarurUiFixture.birthDetails();
      final event = ThiruvarurUiFixture.eventMoment;

      final output = Rule5ChartDataMapper.fromHoroscopeResult(
        result: result,
        birthDetails: birthDetails,
        eventMoment: event,
        isEnglish: true,
      );

      expect(output, isNotNull);

      final alpSignName = output!.chartData.houses
          .singleWhere((h) => h.bhavaNumber == 1)
          .signName;
      final alpBirthHouse = result.rasiChart.houses
          .firstWhere((h) => h.signName == alpSignName)
          .houseNumber;

      for (final summary in output.summaries) {
        expect(summary.planetName, isNot(anyOf('Rahu', 'Ketu')));

        final bhavaSign = RuleChartSupport.signForAlpBhava(
          rasiChart: result.rasiChart,
          alpHouseNumber: alpBirthHouse,
          bhavaNumber: summary.bhavaNumber,
        );
        expect(bhavaSign, isNotNull);

        final position = result.planetResult.positions.singleWhere(
          (p) => p.planetName == summary.planetName,
        );
        expect(position.signName, bhavaSign);
        expect(summary.adhipathyBhavas, isNotEmpty);
        expect(
          summary.adhipathyBhavas,
          [
            for (final sign in RasiSignLord.signsForPlanet(summary.planetName))
              RuleChartSupport.alpBhavaForSign(
                rasiChart: result.rasiChart,
                alpHouseNumber: alpBirthHouse,
                signName: sign,
              )!,
          ]..sort(),
        );
      }
    });

    test('summary lines use readable house and lordship wording', () {
      const summary = Rule5BhavaPlanetSummary(
        bhavaNumber: 6,
        planetName: 'Mars',
        adhipathyBhavas: [6, 11],
        isRetrograde: true,
      );

      expect(
        summary.displayLine(isEnglish: true),
        '^ Mars in 6th house — 6, 11 lordship',
      );
      expect(
        summary.displayLine(isEnglish: false),
        '6ல் ^ செவ்வாய் — 6, 11 ஆதிபதியம்',
      );
    });
  });
}
