import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/engine/calculators/implementations/nakshatra_calculator_impl.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/birth_calculation_input.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/engine_calculation_request.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/lagnam_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/planet_position_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/utils/nakshatra.dart';

void main() {
  group('Nakshatra', () {
    test('resolves nakshatra and pada from Moon longitude', () {
      final result = Nakshatra.resolveFromMoonLongitude(269.842249);
      expect(result.name, 'Uttara Ashadha');
      expect(result.pada, 1);
    });
  });

  group('NakshatraCalculatorImpl', () {
    const calculator = NakshatraCalculatorImpl();
    final input = BirthCalculationInput(
      request: EngineCalculationRequest(
        clientId: '1',
        clientName: 'Ravi',
        dateOfBirth: DateTime(1990, 5, 15),
        timeOfBirth: DateTime(2000, 1, 1, 10, 30),
        birthPlace: 'Chennai, Tamil Nadu, India',
        country: 'India',
        state: 'Tamil Nadu',
        city: 'Chennai',
      ),
    );

    test('returns birth nakshatra from Moon sidereal longitude', () async {
      final result = await calculator.calculate(
        input: input,
        lagnam: const LagnamCalculationResult(signName: 'Mesha'),
        planets: const PlanetPositionCalculationResult(
          positions: [
            PlanetPosition(
              planetName: 'Moon',
              signName: 'Dhanu',
              degree: 29.842249,
              longitude: 269.842249,
            ),
          ],
        ),
      );

      expect(result.name, 'Uttara Ashadha');
      expect(result.pada, 1);
    });

    test('throws when Moon position is missing', () async {
      expect(
        calculator.calculate(
          input: input,
          lagnam: const LagnamCalculationResult(signName: 'Mesha'),
          planets: const PlanetPositionCalculationResult(positions: []),
        ),
        throwsA(isA<StateError>()),
      );
    });
  });
}
