import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HoraCalculator', () {
    const calculator = HoraCalculator();

    final riseSet = RiseSetTimes(
      sunrise: DateTime(2026, 6, 17, 6, 0),
      sunset: DateTime(2026, 6, 17, 18, 30),
      nextSunrise: DateTime(2026, 6, 18, 6, 0),
    );

    test('split_day_night builds 12 day and 12 night horas', () {
      final result = calculator.calculate(
        date: DateTime(2026, 6, 17),
        riseSet: riseSet,
        formula: 'split_day_night',
      );

      expect(result.dayHoras, hasLength(12));
      expect(result.nightHoras, hasLength(12));
      expect(result.dayHoras.first.lord, 'Mercury');
      expect(result.dayHoras.first.start, riseSet.sunrise);
      expect(result.nightHoras.first.start, riseSet.sunset);
    });

    test('sunrise_to_sunrise splits hora crossing sunset into day and night', () {
      final result = calculator.calculate(
        date: DateTime(2026, 6, 17),
        riseSet: riseSet,
        formula: 'sunrise_to_sunrise',
      );

      expect(
        result.dayHoras.length + result.nightHoras.length,
        greaterThanOrEqualTo(24),
      );

      final crossing = result.dayHoras.any(
        (slot) => slot.end == riseSet.sunset,
      );
      final nightStartsAtSunset = result.nightHoras.any(
        (slot) => slot.start == riseSet.sunset,
      );
      expect(crossing || nightStartsAtSunset, isTrue);
    });

    test('slotAt returns active hora lord at a sample time', () {
      final result = calculator.calculate(
        date: DateTime(2026, 6, 17),
        riseSet: riseSet,
        formula: 'split_day_night',
      );

      final slot = HoraCalculator.slotAt(
        result: result,
        time: DateTime(2026, 6, 17, 7, 30),
      );

      expect(slot, isNotNull);
      expect(slot!.start.isBefore(DateTime(2026, 6, 17, 7, 30)), isTrue);
      expect(slot.end.isAfter(DateTime(2026, 6, 17, 7, 30)), isTrue);
    });
    test('slotAt handles UTC-tagged wall-clock components', () {
      final riseSet = RiseSetTimes(
        sunrise: DateTime.utc(2026, 6, 19, 5, 43),
        sunset: DateTime.utc(2026, 6, 19, 18, 37),
        nextSunrise: DateTime.utc(2026, 6, 20, 5, 43),
      );
      final result = calculator.calculate(
        date: DateTime(2026, 6, 19),
        riseSet: riseSet,
        formula: 'sunrise_to_sunrise',
      );
      final slot = HoraCalculator.slotAt(
        result: result,
        time: DateTime(2026, 6, 19, 12, 45),
      );

      expect(slot, isNotNull);
      expect(slot!.number, greaterThan(2));
    });
  });
}
