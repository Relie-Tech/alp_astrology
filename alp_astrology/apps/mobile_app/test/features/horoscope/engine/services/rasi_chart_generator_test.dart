import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/engine/models/lagnam_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/planet_position_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/services/rasi_chart_generator.dart';

void main() {
  group('RasiChartGenerator', () {
    const generator = RasiChartGenerator();

    test('places lagna in house 1 and planets by whole-sign houses', () {
      final chart = generator.generate(
        lagnam: const LagnamCalculationResult(
          signName: 'Mesha',
          degree: 5,
          longitude: 5,
        ),
        planets: const PlanetPositionCalculationResult(
          positions: [
            PlanetPosition(
              planetName: 'Sun',
              signName: 'Mesha',
              longitude: 10,
            ),
            PlanetPosition(
              planetName: 'Moon',
              signName: 'Vrishabha',
              longitude: 35,
            ),
            PlanetPosition(
              planetName: 'Saturn',
              signName: 'Mithuna',
              isRetrograde: true,
              longitude: 65,
            ),
          ],
        ),
      );

      expect(chart.houses, hasLength(12));
      expect(chart.lagnaHouseNumber, 1);
      expect(chart.houses[0].occupantsLabel, 'Lagna, Sun');
      expect(chart.houses[1].occupantsLabel, 'Moon');
      expect(chart.houses[2].occupantsLabel, 'Saturn (R)');
      expect(chart.houses[3].occupantsLabel, 'Empty');
      expect(chart.textDisplay, contains('House 1: Lagna, Sun'));
      expect(chart.textDisplay, contains('House 4: Empty'));
    });

    test('builds text lines for all twelve houses', () {
      final chart = generator.generate(
        lagnam: const LagnamCalculationResult(signName: 'Simha'),
        planets: const PlanetPositionCalculationResult(positions: []),
      );

      expect(chart.houseLines, hasLength(12));
      expect(chart.houseLines.first, 'House 1: Lagna');
      expect(chart.houseLines.last, 'House 12: Empty');
    });
  });
}
