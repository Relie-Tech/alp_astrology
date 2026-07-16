import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PanchaPakshiCalculator', () {
    const calculator = PanchaPakshiCalculator();

    final riseSet = RiseSetTimes(
      sunrise: DateTime(2026, 6, 18, 5, 53, 52),
      sunset: DateTime(2026, 6, 18, 18, 47, 37),
      nextSunrise: DateTime(2026, 6, 19, 5, 53, 52),
    );

    test('Krishna Thursday day yama 1 matches ALP reference row', () {
      final result = calculator.calculate(
        date: DateTime(2026, 6, 18),
        riseSet: riseSet,
        isShuklaPaksha: false,
      );

      expect(result.rows, hasLength(10));
      final first = result.rows.first;
      expect(first.activities[0], PanchaPakshiActivity.sleep);
      expect(first.activities[1], PanchaPakshiActivity.die);
      expect(first.activities[2], PanchaPakshiActivity.eat);
    });

    test('activities rotate each yama', () {
      final result = calculator.calculate(
        date: DateTime(2026, 6, 18),
        riseSet: riseSet,
        isShuklaPaksha: false,
      );

      final second = result.rows[1];
      expect(second.activities[0], PanchaPakshiActivity.die);
      expect(second.activities[1], PanchaPakshiActivity.rule);
      expect(second.activities[2], PanchaPakshiActivity.walk);
    });
  });
}
