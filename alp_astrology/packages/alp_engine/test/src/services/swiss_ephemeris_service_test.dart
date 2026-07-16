import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// Sample birth record: Ravi, Chennai, 1990-05-15 10:30 IST.
final EphemerisBirthInput sampleBirthInput = EphemerisBirthInput(
  dateOfBirth: DateTime(1990, 5, 15),
  timeOfBirthHour: 10,
  timeOfBirthMinute: 30,
  latitude: 13.0827,
  longitude: 80.2707,
  timezone: 'Asia/Kolkata',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SwissEphemerisService', () {
    late SwissEphemerisService service;

    setUp(() {
      service = SwissEphemerisService();
    });

    test('calculates Lahiri sidereal longitudes for sample birth record', () async {
      final positions = await service.calculatePlanetaryLongitudes(sampleBirthInput);

      expect(positions, hasLength(9));
      expect(
        positions.map((position) => position.planetName).toList(),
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

      for (final position in positions) {
        expect(position.longitude, greaterThanOrEqualTo(0));
        expect(position.longitude, lessThan(360));
      }

      final ketu = positions.firstWhere((position) => position.planetName == 'Ketu');
      final rahu = positions.firstWhere((position) => position.planetName == 'Rahu');
      expect(
        (ketu.longitude - (rahu.longitude + 180) % 360).abs(),
        lessThan(0.0001),
      );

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

    test('maps raw ephemeris positions to domain PlanetPosition', () async {
      final domainPositions =
          await service.calculateDomainPlanetPositions(sampleBirthInput);

      expect(domainPositions, hasLength(9));
      expect(domainPositions.first.planetName, 'Sun');
      expect(domainPositions.first.house, 0);
      expect(domainPositions.first.sign, isEmpty);
    });
  });
}
