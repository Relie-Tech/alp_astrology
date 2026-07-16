import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sample birth record planetary longitudes (Lahiri)', () async {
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

    expect(positions, hasLength(9));

    print('Swiss Ephemeris — sample birth record (Lahiri sidereal)');
    print('DOB: 1990-05-15  Time: 10:30  Timezone: Asia/Kolkata');
    print('Latitude: 13.0827  Longitude: 80.2707');
    print('---');
    for (final position in positions) {
      final retrograde = position.isRetrograde ? ' (R)' : '';
      print(
        '${position.planetName.padRight(8)} ${position.longitude.toStringAsFixed(6)}°$retrograde',
      );
    }
  });
}
