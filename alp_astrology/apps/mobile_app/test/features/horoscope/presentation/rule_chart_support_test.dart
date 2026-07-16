import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/engine/models/planet_position_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/mappers/rule_chart_support.dart';

import '../test_support/thiruvarur_ui_fixture.dart';

void main() {
  group('RuleChartSupport.lordPositionsAtBirth', () {
    test('includes opposite node when nakshatra lord is Rahu or Ketu', () {
      final planets = ThiruvarurUiFixture.horoscopeResult().planetResult;

      final rahuLords = RuleChartSupport.lordPositionsAtBirth(
        planetResult: planets,
        lordNames: const ['Rahu'],
      );
      expect(
        rahuLords.map((position) => position.planetName).toSet(),
        {'Rahu', 'Ketu'},
      );

      final ketuLords = RuleChartSupport.lordPositionsAtBirth(
        planetResult: planets,
        lordNames: const ['Ketu'],
      );
      expect(
        ketuLords.map((position) => position.planetName).toSet(),
        {'Rahu', 'Ketu'},
      );
    });

    test('does not duplicate when both nodes are requested', () {
      final planets = PlanetPositionCalculationResult(
        positions: ThiruvarurUiFixture.horoscopeResult().planetResult.positions,
      );

      final positions = RuleChartSupport.lordPositionsAtBirth(
        planetResult: planets,
        lordNames: const ['Rahu', 'Ketu'],
      );

      expect(
        positions.map((position) => position.planetName).toList(),
        ['Rahu', 'Ketu'],
      );
    });
  });
}
