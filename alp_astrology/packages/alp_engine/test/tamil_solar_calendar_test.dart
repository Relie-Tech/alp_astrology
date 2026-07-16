import 'package:alp_engine/src/utils/tamil_solar_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TamilSolarCalendar', () {
    test('maps sidereal Sun longitude to Tamil month', () {
      expect(
        TamilSolarCalendar.monthFromSunLongitude(65),
        'Aani',
      );
      expect(
        TamilSolarCalendar.monthFromSunLongitude(95),
        'Aadi',
      );
    });

    test('counts day from sankranti calendar date', () {
      final sankranti = DateTime(2026, 6, 15, 10, 30);

      expect(
        TamilSolarCalendar.dayNumber(
          sankranti: sankranti,
          sunrise: DateTime(2026, 6, 15, 5, 53, 52),
        ),
        1,
      );

      expect(
        TamilSolarCalendar.dayNumber(
          sankranti: sankranti,
          sunrise: DateTime(2026, 6, 16, 5, 53, 52),
        ),
        2,
      );

      expect(
        TamilSolarCalendar.dayNumber(
          sankranti: sankranti,
          sunrise: DateTime(2026, 6, 18, 5, 53, 52),
        ),
        4,
      );
    });

    test('allows Tamil solar day beyond 31 when sankranti span requires it', () {
      final sankranti = DateTime(1999, 6, 15, 8, 0);
      expect(
        TamilSolarCalendar.dayNumber(
          sankranti: sankranti,
          sunrise: DateTime(1999, 7, 16, 5, 53, 52),
        ),
        32,
      );
    });

    test('approximate fallback stays within 1 to 30', () {
      expect(
        TamilSolarCalendar.approximateDayFromSunLongitude(89.5),
        30,
      );
      expect(
        TamilSolarCalendar.approximateDayFromSunLongitude(60.2),
        1,
      );
    });

    test('uses sankranti calendar date as day one even after sunrise', () {
      final sankranti = DateTime(2026, 6, 13, 14, 0);

      expect(
        TamilSolarCalendar.dayNumber(
          sankranti: sankranti,
          sunrise: DateTime(2026, 6, 13, 5, 53, 52),
        ),
        1,
      );

      expect(
        TamilSolarCalendar.dayNumber(
          sankranti: sankranti,
          sunrise: DateTime(2026, 6, 17, 5, 53, 52),
        ),
        5,
      );
    });
  });
}
