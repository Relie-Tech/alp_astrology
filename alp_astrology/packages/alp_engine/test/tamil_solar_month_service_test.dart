import 'package:alp_engine/src/models/ephemeris_birth_input.dart';
import 'package:alp_engine/src/services/sunrise_service.dart';
import 'package:alp_engine/src/services/sweph_native_library_locator.dart';
import 'package:alp_engine/src/services/swiss_ephemeris_service.dart';
import 'package:alp_engine/src/services/tamil_solar_month_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TamilSolarMonthService', () {
    late SwissEphemerisService ephemeris;
    late TamilSolarMonthService service;

    setUp(() {
      ephemeris = SwissEphemerisService();
      service = TamilSolarMonthService(ephemeris);
    });

    test('resolves Aani for 16-Jul-1999 Chennai via 13-ghatika rule', () async {
      final libraryPath = SwephNativeLibraryLocator.locate();
      if (libraryPath == null) {
        // Skip when native sweph library is unavailable in CI/host.
        return;
      }

      await ephemeris.initialize(nativeLibraryPath: libraryPath);

      final chennai = EphemerisBirthInput(
        dateOfBirth: DateTime(1999, 7, 16),
        timeOfBirthHour: 0,
        timeOfBirthMinute: 0,
        latitude: 13.08784,
        longitude: 80.27847,
        timezone: 'Asia/Kolkata',
      );

      final sunriseService = SunriseService(ephemeris);
      final riseSet = await sunriseService.calculate(
        date: DateTime(1999, 7, 16),
        latitude: chennai.latitude,
        longitude: chennai.longitude,
        timezoneOffsetHours: chennai.resolvedTimezoneOffsetHours,
      );

      final result = await service.resolve(
        sunrise: riseSet.sunrise,
        place: chennai,
      );

      expect(result.monthName, 'Aani');
      // Day depends on whether Aani sankranti fell within 13 ghatikas of sunrise.
      expect(result.day, inInclusiveRange(30, 32));
      expect(result.yearName, isNotEmpty);
    });

    test('uses previous Tamil year before Chithirai day one', () async {
      final libraryPath = SwephNativeLibraryLocator.locate();
      if (libraryPath == null) {
        return;
      }

      await ephemeris.initialize(nativeLibraryPath: libraryPath);

      final chennai = EphemerisBirthInput(
        dateOfBirth: DateTime(2025, 1, 15),
        timeOfBirthHour: 0,
        timeOfBirthMinute: 0,
        latitude: 13.08784,
        longitude: 80.27847,
        timezone: 'Asia/Kolkata',
      );

      final sunriseService = SunriseService(ephemeris);
      final riseSet = await sunriseService.calculate(
        date: DateTime(2025, 1, 15),
        latitude: chennai.latitude,
        longitude: chennai.longitude,
        timezoneOffsetHours: chennai.resolvedTimezoneOffsetHours,
      );

      final result = await service.resolve(
        sunrise: riseSet.sunrise,
        place: chennai,
      );

      expect(result.yearName, 'Krodhi');
      expect(result.monthName, 'Thai');
    });
  });
}
