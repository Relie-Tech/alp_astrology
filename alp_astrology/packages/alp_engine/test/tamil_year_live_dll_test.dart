import 'package:alp_engine/src/models/ephemeris_birth_input.dart';
import 'package:alp_engine/src/services/sunrise_service.dart';
import 'package:alp_engine/src/services/swiss_ephemeris_service.dart';
import 'package:alp_engine/src/services/tamil_solar_month_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Tamil year after Chithirai is not year-1 fallback', () async {
    const dll =
        r'D:\flutter_pub_cache\hosted\pub.dev\sweph-3.2.1+2.10.3\example.dart\sweph.dll';
    final ephemeris = SwissEphemerisService();
    try {
      await ephemeris.initialize(nativeLibraryPath: dll);
    } catch (_) {
      // Skip when native library unavailable.
      return;
    }

    final service = TamilSolarMonthService(ephemeris);
    final sunriseService = SunriseService(ephemeris);
    final chennai = EphemerisBirthInput(
      dateOfBirth: DateTime(2000, 1, 1),
      timeOfBirthHour: 0,
      timeOfBirthMinute: 0,
      latitude: 13.08784,
      longitude: 80.27847,
      timezone: 'Asia/Kolkata',
    );

    Future<String> yearOn(DateTime date) async {
      final rise = await sunriseService.calculate(
        date: date,
        latitude: chennai.latitude,
        longitude: chennai.longitude,
        timezoneOffsetHours: chennai.resolvedTimezoneOffsetHours,
      );
      final result = await service.resolve(
        sunrise: rise.sunrise,
        place: chennai,
      );
      return result.yearName;
    }

    expect(await yearOn(DateTime(2026, 7, 31)), 'Parabhava');
    expect(await yearOn(DateTime(2025, 7, 31)), 'Visvavasu');
    expect(await yearOn(DateTime(2026, 1, 15)), 'Visvavasu');
    expect(await yearOn(DateTime(2026, 4, 14)), 'Parabhava');
  });
}
