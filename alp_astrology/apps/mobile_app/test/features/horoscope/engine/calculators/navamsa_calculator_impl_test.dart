import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/engine/calculators/implementations/navamsa_calculator_impl.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/lagnam_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/planet_position_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/utils/navamsa.dart';

void main() {
  group('Navamsa', () {
    test('resolves Navamsa sign from sidereal longitude', () {
      final sun = Navamsa.resolveFromLongitude(30.389082);
      expect(sun.signName, 'Makara');
      expect(sun.signNumber, 10);

      final moon = Navamsa.resolveFromLongitude(269.842249);
      expect(moon.signName, 'Dhanu');
      expect(moon.signNumber, 9);
    });
  });

  group('NavamsaCalculatorImpl', () {
    const calculator = NavamsaCalculatorImpl();

    const planets = PlanetPositionCalculationResult(
      positions: [
        PlanetPosition(
          planetName: 'Sun',
          signName: 'Vrishabha',
          degree: 0.389082,
          longitude: 30.389082,
        ),
        PlanetPosition(
          planetName: 'Moon',
          signName: 'Dhanu',
          degree: 29.842249,
          longitude: 269.842249,
        ),
        PlanetPosition(
          planetName: 'Mars',
          signName: 'Kumbha',
          degree: 24.391421,
          longitude: 324.391421,
        ),
        PlanetPosition(
          planetName: 'Mercury',
          signName: 'Mesha',
          degree: 14.324952,
          longitude: 14.324952,
        ),
        PlanetPosition(
          planetName: 'Jupiter',
          signName: 'Mithuna',
          degree: 15.760772,
          longitude: 75.760772,
        ),
        PlanetPosition(
          planetName: 'Venus',
          signName: 'Meena',
          degree: 18.759908,
          longitude: 348.759908,
        ),
        PlanetPosition(
          planetName: 'Saturn',
          signName: 'Makara',
          degree: 1.528514,
          longitude: 271.528514,
        ),
        PlanetPosition(
          planetName: 'Rahu',
          signName: 'Makara',
          degree: 17.628795,
          longitude: 287.628795,
        ),
        PlanetPosition(
          planetName: 'Ketu',
          signName: 'Karka',
          degree: 17.628795,
          longitude: 107.628795,
        ),
      ],
    );

    test('returns Navamsa for all grahas and lagna', () async {
      final result = await calculator.calculate(
        lagnam: const LagnamCalculationResult(
          signName: 'Simha',
          degree: 12.5,
          longitude: 132.5,
        ),
        planets: planets,
      );

      expect(result.positions, hasLength(10));
      expect(
        result.positions.map((entry) => entry.bodyName).toList(),
        <String>[
          'Sun',
          'Moon',
          'Mars',
          'Mercury',
          'Jupiter',
          'Venus',
          'Saturn',
          'Rahu',
          'Ketu',
          'Lagna',
        ],
      );

      expect(result.positions.first.signName, 'Makara');
      expect(result.positions.first.signNumber, 10);
      expect(result.positions.last.bodyName, 'Lagna');
      expect(result.positions.last.signNumber, greaterThanOrEqualTo(1));
      expect(result.positions.last.signNumber, lessThanOrEqualTo(12));
    });

    test('throws when lagna longitude is missing', () async {
      expect(
        calculator.calculate(
          lagnam: const LagnamCalculationResult(signName: 'Simha'),
          planets: planets,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
