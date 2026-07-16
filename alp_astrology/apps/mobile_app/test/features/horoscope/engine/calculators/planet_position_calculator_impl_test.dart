import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/engine/calculators/implementations/planet_position_calculator_impl.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/birth_calculation_input.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/engine_calculation_request.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/lagnam_calculation_result.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PlanetPositionCalculatorImpl', () {
    late PlanetPositionCalculatorImpl calculator;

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
        latitude: 13.0827,
        longitude: 80.2707,
        timezone: 'Asia/Kolkata',
      ),
    );

    setUp(() {
      calculator = PlanetPositionCalculatorImpl();
    });

    test('returns nine Lahiri sidereal planet positions', () async {
      final result = await calculator.calculate(
        input: input,
        lagnam: const LagnamCalculationResult(signName: 'Pending'),
      );

      expect(result.positions, hasLength(9));
      expect(
        result.positions.map((planet) => planet.planetName),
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
        ],
      );

      final sun = result.positions.first;
      expect(sun.signName, 'Vrishabha');
      expect(sun.longitude, closeTo(30.389082, 0.001));
      expect(sun.degree, closeTo(0.389082, 0.001));
    });
  });
}
