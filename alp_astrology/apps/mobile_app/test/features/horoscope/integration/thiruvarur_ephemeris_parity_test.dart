import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/engine/calculators/implementations/lagnam_calculator_impl.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/birth_calculation_input.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/engine_calculation_request.dart';

import '../test_support/thiruvarur_ui_fixture.dart';

/// Compares live Swiss Ephemeris lagnam against [ThiruvarurUiFixture.lagnaLongitudeDegrees].
///
/// Run when ephemeris native libs are available (device / CI with sweph).
/// Failing delta documents gap vs old app — do not hardcode fixes in lib/.
void main() {
  group('Thiruvarur ephemeris parity', () {
    test(
      'computed lagna is within 1 arcminute of golden reference',
      () async {
        const goldenLagna = ThiruvarurUiFixture.lagnaLongitudeDegrees;
        final birth = ThiruvarurUiFixture.birthDetails();

        final calculator = LagnamCalculatorImpl();
        final result = await calculator.calculate(
          BirthCalculationInput(
            request: EngineCalculationRequest(
              clientId: birth.clientId,
              clientName: birth.name,
              dateOfBirth: birth.dateOfBirth,
              timeOfBirth: birth.timeOfBirth,
              birthPlace: birth.city,
              country: birth.country,
              state: birth.state,
              city: birth.city,
              latitude: birth.latitude,
              longitude: birth.longitude,
              timezone: birth.timezone,
            ),
          ),
        );

        final computed = result.longitude!;
        final deltaArcminutes = (computed - goldenLagna).abs() * 60;

        expect(
          deltaArcminutes,
          lessThan(1.0),
          reason: 'Ephemeris lagna ${result.signName} ${result.degree}° '
              '(lon=$computed) vs golden $goldenLagna — '
              'see docs/OLD_APP_PARITY.md',
        );
      },
      skip: _skipWithoutEphemeris(),
    );
  });
}

String? _skipWithoutEphemeris() {
  // Swiss Ephemeris often unavailable in Windows CI without DLL.
  const force = bool.fromEnvironment('RUN_EPHEMERIS_PARITY');
  if (!force) {
    return 'Set --dart-define=RUN_EPHEMERIS_PARITY=true with sweph available';
  }
  return null;
}
