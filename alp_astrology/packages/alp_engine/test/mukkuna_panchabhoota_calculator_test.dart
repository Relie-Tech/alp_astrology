import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MukkunaVelaiCalculator', () {
    const calculator = MukkunaVelaiCalculator();

    final riseSet = RiseSetTimes(
      sunrise: DateTime(2026, 6, 18, 5, 53, 52),
      sunset: DateTime(2026, 6, 18, 18, 47, 37),
      nextSunrise: DateTime(2026, 6, 19, 5, 53, 52),
    );

    test('builds sixteen guna slots from sunrise to next sunrise', () {
      final result = calculator.calculate(
        date: DateTime(2026, 6, 18),
        riseSet: riseSet,
      );

      expect(result.slots, hasLength(16));
      expect(result.slots.first.labelKey, 'sathvikam');
      expect(result.slots.first.start, riseSet.sunrise);
      expect(result.slots[1].labelKey, 'rakshasam');
      expect(result.slots[2].labelKey, 'thamasam');
      expect(result.slots.last.end, riseSet.nextSunrise);
    });

    test('first slot matches ALP reference end time', () {
      final result = calculator.calculate(
        date: DateTime(2026, 6, 18),
        riseSet: riseSet,
      );

      expect(result.slots.first.end, DateTime(2026, 6, 18, 7, 23, 52));
    });

    test('weekday gunas match Agastya order (Mon Sathvikam, Tue Rakshasam)', () {
      final mondayResult = calculator.calculate(
        date: DateTime(2026, 6, 22), // Monday
        riseSet: riseSet,
      );
      expect(mondayResult.slots.first.labelKey, 'sathvikam');

      final tuesdayResult = calculator.calculate(
        date: DateTime(2026, 6, 23), // Tuesday
        riseSet: riseSet,
      );
      expect(tuesdayResult.slots.first.labelKey, 'rakshasam');

      final sundayResult = calculator.calculate(
        date: DateTime(2026, 6, 21), // Sunday
        riseSet: riseSet,
      );
      expect(sundayResult.slots.first.labelKey, 'thamasam');
    });
  });

  group('PanchabhootaCalculator', () {
    const calculator = PanchabhootaCalculator();

    final riseSet = RiseSetTimes(
      sunrise: DateTime(2026, 6, 18, 5, 53, 52),
      sunset: DateTime(2026, 6, 18, 18, 47, 37),
      nextSunrise: DateTime(2026, 6, 19, 5, 53, 52),
    );

    test('subdivides each mukkuna slot into five elements', () {
      final result = calculator.calculate(
        date: DateTime(2026, 6, 18),
        riseSet: riseSet,
      );

      expect(result.slots, hasLength(80));
      expect(result.slots.first.labelKey, 'ether_male');
      expect(result.slots.last.end, riseSet.nextSunrise);
    });

    test('first five slots match ALP reference durations', () {
      final result = calculator.calculate(
        date: DateTime(2026, 6, 18),
        riseSet: riseSet,
      );

      expect(result.slots[0].start, DateTime(2026, 6, 18, 5, 53, 52));
      expect(result.slots[0].end, DateTime(2026, 6, 18, 6, 23, 52));
      expect(result.slots[1].labelKey, 'earth_male');
      expect(result.slots[1].end, DateTime(2026, 6, 18, 6, 29, 52));
      expect(result.slots[2].labelKey, 'water_female');
      expect(result.slots[2].end, DateTime(2026, 6, 18, 6, 41, 52));
      expect(result.slots[3].labelKey, 'fire');
      expect(result.slots[3].end, DateTime(2026, 6, 18, 6, 59, 52));
      expect(result.slots[4].labelKey, 'air');
      expect(result.slots[4].end, DateTime(2026, 6, 18, 7, 23, 52));
    });

    test('weekday elements start with classical rulers', () {
      final sun = calculator.calculate(date: DateTime(2026, 6, 21), riseSet: riseSet);
      expect(sun.slots.first.labelKey, 'fire');

      final mon = calculator.calculate(date: DateTime(2026, 6, 22), riseSet: riseSet);
      expect(mon.slots.first.labelKey, 'water_female');

      final tue = calculator.calculate(date: DateTime(2026, 6, 23), riseSet: riseSet);
      expect(tue.slots.first.labelKey, 'fire');

      final wed = calculator.calculate(date: DateTime(2026, 6, 24), riseSet: riseSet);
      expect(wed.slots.first.labelKey, 'earth_male');

      final thu = calculator.calculate(date: DateTime(2026, 6, 18), riseSet: riseSet);
      expect(thu.slots.first.labelKey, 'ether_male');

      final fri = calculator.calculate(date: DateTime(2026, 6, 19), riseSet: riseSet);
      expect(fri.slots.first.labelKey, 'water_female');

      final sat = calculator.calculate(date: DateTime(2026, 6, 20), riseSet: riseSet);
      expect(sat.slots.first.labelKey, 'air');
    });
  });
}
