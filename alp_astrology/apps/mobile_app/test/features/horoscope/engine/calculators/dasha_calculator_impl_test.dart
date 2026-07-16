import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/engine/calculators/implementations/dasha_calculator_impl.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/birth_calculation_input.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/engine_calculation_request.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/lagnam_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/nakshatra_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/planet_position_calculation_result.dart';

void main() {
  group('DashaCalculatorImpl', () {
    const calculator = DashaCalculatorImpl();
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

    const planets = PlanetPositionCalculationResult(
      positions: [
        PlanetPosition(
          planetName: 'Moon',
          signName: 'Dhanu',
          degree: 29.842249,
          longitude: 269.842249,
        ),
      ],
    );

    test('returns Vimshottari dasha from Moon and nakshatra', () async {
      final result = await calculator.calculate(
        input: input,
        lagnam: const LagnamCalculationResult(signName: 'Simha'),
        planets: planets,
        nakshatra: const NakshatraCalculationResult(
          name: 'Uttara Ashadha',
          pada: 1,
        ),
      );

      expect(result.currentDashaLord, isNotEmpty);
      expect(result.currentAntardasha.lord, isNotEmpty);
      expect(result.currentAntardasha.pathLabel, contains('/'));
      expect(result.currentPratyantardasha.pathLabel, contains('/'));
      expect(result.currentSookshmadasha.pathLabel, contains('/'));
      expect(result.currentPranadasha.pathLabel, contains('/'));
      expect(result.balanceAtBirth.lord, 'Sun');
      expect(result.timeline.mahadashas, isNotEmpty);
      expect(result.antardashaTimeline.periods, isNotEmpty);
      expect(result.antardashaTimeline.allPratyantardashas, isNotEmpty);
      expect(result.antardashaTimeline.allSookshmadashas, isNotEmpty);
      expect(result.antardashaTimeline.allPranadashas, isNotEmpty);
      expect(result.summaryLines.first, contains('Current Mahadasha'));
      expect(result.summaryLines[3], contains('Current Sookshma'));
      expect(result.summaryLines[4], contains('Current Prana'));
      expect(result.balanceRemaining.lord, result.currentMahadasha.lord);
      expect(result.balanceRemaining.monthsPart, lessThan(12));
      expect(result.summaryLines.last, contains('Balance Remaining'));
    });

    test('throws when Moon longitude is missing', () async {
      expect(
        calculator.calculate(
          input: input,
          lagnam: const LagnamCalculationResult(signName: 'Simha'),
          planets: const PlanetPositionCalculationResult(positions: []),
          nakshatra: const NakshatraCalculationResult(name: 'Uttara Ashadha'),
        ),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
