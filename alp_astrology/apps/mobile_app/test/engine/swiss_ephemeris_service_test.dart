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
    for (final position in positions) {
      expect(position.longitude, greaterThanOrEqualTo(0.0));
      expect(position.longitude, lessThan(360.0));
      expect(position.planetName, isNotEmpty);
    }
  });
}
