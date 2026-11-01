import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AlpMandiEngine', () {
    test('Day birth — Thursday uses 10 ghatikas (10/30 = 1/3 of day)', () {
      final birth = DateTime(1974, 12, 26, 9, 20, 0); // Thursday 9:20 AM
      final sunrise = DateTime(1974, 12, 26, 6, 25, 0);
      final sunset = DateTime(1974, 12, 26, 17, 58, 0); // 693 minutes
      final nextSunrise = DateTime(1974, 12, 27, 6, 25, 30);

      final mandiTime = AlpMandiEngine.calculateMandiRisingTime(
        birthDateTime: birth,
        sunrise: sunrise,
        sunset: sunset,
        nextSunrise: nextSunrise,
      );

      // 693 minutes * 1/3 = 231 minutes from 6:25 AM = 10:16 AM
      expect(mandiTime.hour, 10);
      expect(mandiTime.minute, 16);
    });

    test('Day birth — Saturday uses 2 ghatikas (2/30 = 1/15 of day)', () {
      final birth = DateTime(2026, 7, 4, 11, 0, 0); // Saturday 11:00 AM
      final sunrise = DateTime(2026, 7, 4, 6, 0, 0);
      final sunset = DateTime(2026, 7, 4, 18, 0, 0); // 720 minutes
      final nextSunrise = DateTime(2026, 7, 5, 6, 0, 0);

      final mandiTime = AlpMandiEngine.calculateMandiRisingTime(
        birthDateTime: birth,
        sunrise: sunrise,
        sunset: sunset,
        nextSunrise: nextSunrise,
      );

      // 720 minutes * 2/30 = 48 minutes from 6:00 AM = 6:48 AM
      expect(mandiTime.hour, 6);
      expect(mandiTime.minute, 48);
    });

    test('Night birth before midnight — Sunday night uses 10 ghatikas', () {
      final birth = DateTime(2026, 7, 5, 21, 30, 0); // Sunday 9:30 PM
      final sunrise = DateTime(2026, 7, 5, 6, 0, 0);
      final sunset = DateTime(2026, 7, 5, 18, 0, 0);
      final nextSunrise = DateTime(2026, 7, 6, 6, 0, 0); // 720 minutes night

      final mandiTime = AlpMandiEngine.calculateMandiRisingTime(
        birthDateTime: birth,
        sunrise: sunrise,
        sunset: sunset,
        nextSunrise: nextSunrise,
      );

      // 720 minutes * 10/30 = 240 minutes = 4 hours from 18:00 = 22:00 (10:00 PM)
      expect(mandiTime.hour, 22);
      expect(mandiTime.minute, 0);
    });

    test('Night birth after midnight — Monday 3:00 AM belongs to Sunday night', () {
      final birth = DateTime(2026, 7, 6, 3, 0, 0); // Monday 3:00 AM (before 6 AM sunrise)
      final sunrise = DateTime(2026, 7, 6, 6, 0, 0);
      final sunset = DateTime(2026, 7, 6, 18, 0, 0);
      final nextSunrise = DateTime(2026, 7, 7, 6, 0, 0);
      final prevSunset = DateTime(2026, 7, 5, 18, 0, 0);

      final mandiTime = AlpMandiEngine.calculateMandiRisingTime(
        birthDateTime: birth,
        sunrise: sunrise,
        sunset: sunset,
        nextSunrise: nextSunrise,
        prevSunset: prevSunset,
      );

      // Sunday night = 10 ghatikas = 4 hours after prevSunset (18:00) = 22:00 on Sunday July 5
      expect(mandiTime.day, 5);
      expect(mandiTime.hour, 22);
      expect(mandiTime.minute, 0);
    });
  });
}

