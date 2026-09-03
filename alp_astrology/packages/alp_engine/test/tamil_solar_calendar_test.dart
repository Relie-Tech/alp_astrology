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

    test('day one stays on sankranti date when within 13 ghatikas of sunrise', () {
      final sunrise = DateTime(2026, 6, 15, 5, 53, 52);
      final sankranti = DateTime(2026, 6, 15, 10, 30);

      final dayOne = TamilSolarCalendar.dayOneDate(
        sankranti: sankranti,
        sunriseOnSankrantiDay: sunrise,
      );
      expect(dayOne, DateTime(2026, 6, 15));

      expect(
        TamilSolarCalendar.dayNumber(
          dayOne: dayOne,
          sunrise: sunrise,
        ),
        1,
      );
      expect(
        TamilSolarCalendar.dayNumber(
          dayOne: dayOne,
          sunrise: DateTime(2026, 6, 16, 5, 53, 52),
        ),
        2,
      );
      expect(
        TamilSolarCalendar.dayNumber(
          dayOne: dayOne,
          sunrise: DateTime(2026, 6, 18, 5, 53, 52),
        ),
        4,
      );
    });

    test('day one moves to next day when sankranti is after 13 ghatikas', () {
      final sunrise = DateTime(2026, 6, 13, 5, 53, 52);
      // Sunrise + 5h12m ≈ 11:05; 14:00 is after the limit.
      final sankranti = DateTime(2026, 6, 13, 14, 0);

      final dayOne = TamilSolarCalendar.dayOneDate(
        sankranti: sankranti,
        sunriseOnSankrantiDay: sunrise,
      );
      expect(dayOne, DateTime(2026, 6, 14));

      expect(
        TamilSolarCalendar.dayNumber(
          dayOne: dayOne,
          sunrise: DateTime(2026, 6, 14, 5, 53, 52),
        ),
        1,
      );
      expect(
        TamilSolarCalendar.dayNumber(
          dayOne: dayOne,
          sunrise: DateTime(2026, 6, 17, 5, 53, 52),
        ),
        4,
      );
    });

    test('allows Tamil solar day beyond 31 when sankranti span requires it', () {
      final dayOne = DateTime(1999, 6, 15);
      expect(
        TamilSolarCalendar.dayNumber(
          dayOne: dayOne,
          sunrise: DateTime(1999, 7, 16, 5, 53, 52),
        ),
        32,
      );
    });

    test('year cycle matches Visvavasu for Chithirai 2025', () {
      expect(
        TamilSolarCalendar.yearNameForChithiraiYear(2025),
        'Visvavasu',
      );
      expect(
        TamilSolarCalendar.yearNameForChithiraiYear(2024),
        'Krodhi',
      );
      expect(
        TamilSolarCalendar.yearNameForChithiraiYear(2026),
        'Parabhava',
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
  });
}
