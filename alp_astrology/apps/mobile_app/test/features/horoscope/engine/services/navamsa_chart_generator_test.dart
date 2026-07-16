import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/engine/models/navamsa_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/navamsa_position.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/planet_position_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/services/navamsa_chart_generator.dart';

void main() {
  group('NavamsaChartGenerator', () {
    const generator = NavamsaChartGenerator();

    const navamsa = NavamsaCalculationResult(
      positions: [
        NavamsaPosition(bodyName: 'Sun', signName: 'Makara', signNumber: 10),
        NavamsaPosition(bodyName: 'Moon', signName: 'Dhanu', signNumber: 9),
        NavamsaPosition(bodyName: 'Mars', signName: 'Kumbha', signNumber: 11),
        NavamsaPosition(bodyName: 'Mercury', signName: 'Mesha', signNumber: 1),
        NavamsaPosition(bodyName: 'Jupiter', signName: 'Mithuna', signNumber: 3),
        NavamsaPosition(bodyName: 'Venus', signName: 'Meena', signNumber: 12),
        NavamsaPosition(
          bodyName: 'Saturn',
          signName: 'Makara',
          signNumber: 10,
        ),
        NavamsaPosition(bodyName: 'Rahu', signName: 'Makara', signNumber: 10),
        NavamsaPosition(bodyName: 'Ketu', signName: 'Karka', signNumber: 4),
        NavamsaPosition(bodyName: 'Lagna', signName: 'Tula', signNumber: 7),
      ],
    );

    test('places lagna in house 1 and grahas by Navamsa sign', () {
      final chart = generator.generate(navamsa: navamsa);

      expect(chart.houses, hasLength(12));
      expect(chart.lagnaHouseNumber, 1);
      expect(chart.houses[0].signName, 'Tula');
      expect(chart.houses[0].occupantsLabel, 'Lagna');
      expect(chart.houses[2].signName, 'Dhanu');
      expect(chart.houses[2].occupantsLabel, 'Moon');
      expect(chart.houses[3].signName, 'Makara');
      expect(chart.houses[3].occupantsLabel, 'Sun, Saturn, Rahu');
      expect(chart.textDisplay, contains('House 4: Sun, Saturn, Rahu'));
    });

    test('marks retrograde grahas from rasi positions', () {
      final chart = generator.generate(
        navamsa: navamsa,
        planets: const PlanetPositionCalculationResult(
          positions: [
            PlanetPosition(
              planetName: 'Saturn',
              signName: 'Makara',
              isRetrograde: true,
              longitude: 271.528514,
            ),
          ],
        ),
      );

      expect(chart.houses[3].occupantsLabel, 'Sun, Saturn (R), Rahu');
    });

    test('builds text lines for all twelve houses', () {
      final chart = generator.generate(navamsa: navamsa);

      expect(chart.houseLines, hasLength(12));
      expect(chart.houseLines.first, 'House 1: Lagna');
      expect(chart.houseLines.last, 'House 12: Empty');
    });
  });
}
