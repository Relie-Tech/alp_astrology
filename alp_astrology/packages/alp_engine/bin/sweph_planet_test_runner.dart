import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// Console runner for a single Swiss Ephemeris planetary longitude test.
///
/// Run from `packages/alp_engine`:
/// `flutter test bin/sweph_planet_test_runner.dart`
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sample birth record planetary longitudes', () async {
    final input = EphemerisBirthInput(
      dateOfBirth: DateTime(1990, 5, 15),
      timeOfBirthHour: 10,
      timeOfBirthMinute: 30,
      latitude: 13.0827,
      longitude: 80.2707,
      timezone: 'Asia/Kolkata',
    );

    final service = SwissEphemerisService();
    final positions = await service.calculatePlanetaryLongitudes(input);

    print('Swiss Ephemeris planetary longitudes');
    for (final position in positions) {
      print('${position.planetName}: ${position.longitude.toStringAsFixed(6)}°');
    }

    expect(positions, isNotEmpty);
  });
}
