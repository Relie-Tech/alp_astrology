import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/engine/calculators/implementations/lagnam_calculator_impl.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/birth_calculation_input.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/engine_calculation_request.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LagnamCalculatorImpl', () {
    final calculator = LagnamCalculatorImpl();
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

    test('returns ascendant degree and rasi from Swiss Ephemeris', () async {
      final result = await calculator.calculate(input);
      expect(result.signName, isNotEmpty);
      expect(result.degree, isNotNull);
      expect(result.longitude, isNotNull);
      expect(result.degree!, inInclusiveRange(0, 30));
      expect(result.longitude!, inInclusiveRange(0, 360));
      expect(result.ascendantRasi, result.signName);
      expect(result.lagnamName, result.signName);
    });

    test('throws when latitude or longitude is missing', () async {
      final missingCoordsInput = BirthCalculationInput(
        request: EngineCalculationRequest(
          clientId: '1',
          clientName: 'Ravi',
          dateOfBirth: DateTime(1990, 5, 15),
          timeOfBirth: DateTime(2000, 1, 1, 10, 30),
          birthPlace: 'Chennai, Tamil Nadu, India',
          country: 'India',
          state: 'Tamil Nadu',
          city: 'Chennai',
          timezone: 'Asia/Kolkata',
        ),
      );

      expect(
        calculator.calculate(missingCoordsInput),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
