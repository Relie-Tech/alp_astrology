import 'package:alp_engine/src/models/age_result.dart';
import 'package:alp_engine/src/services/age_calculation_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = AgeCalculationService();

  group('AgeCalculationService', () {
    test('matches multi-decade example from specification', () {
      final result = service.calculate(
        birthDateTime: DateTime(1974, 12, 26, 9, 20, 0),
        currentDateTime: DateTime(2026, 6, 21, 9, 34, 0),
      );

      expect(
        result,
        const AgeResult(
          years: 51,
          months: 5,
          days: 26,
          hours: 0,
          minutes: 14,
          seconds: 0,
        ),
      );
    });

    test('returns zero components on the same instant', () {
      final moment = DateTime(2026, 6, 21, 9, 34, 0);

      expect(
        service.calculate(
          birthDateTime: moment,
          currentDateTime: moment,
        ),
        const AgeResult(
          years: 0,
          months: 0,
          days: 0,
          hours: 0,
          minutes: 0,
          seconds: 0,
        ),
      );
    });

    test('handles same calendar day with different clock times', () {
      expect(
        service.calculate(
          birthDateTime: DateTime(2026, 6, 21, 9, 20, 0),
          currentDateTime: DateTime(2026, 6, 21, 9, 34, 15),
        ),
        const AgeResult(
          years: 0,
          months: 0,
          days: 0,
          hours: 0,
          minutes: 14,
          seconds: 15,
        ),
      );
    });

    test('handles leap-year birth on Feb 29 across non-leap years', () {
      expect(
        service.calculate(
          birthDateTime: DateTime(2000, 2, 29, 12, 0, 0),
          currentDateTime: DateTime(2021, 2, 28, 12, 0, 0),
        ),
        const AgeResult(
          years: 21,
          months: 0,
          days: 0,
          hours: 0,
          minutes: 0,
          seconds: 0,
        ),
      );
    });

    test('handles leap-year birth through a subsequent leap day', () {
      expect(
        service.calculate(
          birthDateTime: DateTime(2000, 2, 29, 8, 30, 0),
          currentDateTime: DateTime(2024, 2, 29, 8, 30, 0),
        ),
        const AgeResult(
          years: 24,
          months: 0,
          days: 0,
          hours: 0,
          minutes: 0,
          seconds: 0,
        ),
      );
    });

    test('handles different month lengths with day clamping', () {
      expect(
        service.calculate(
          birthDateTime: DateTime(2020, 1, 31, 10, 0, 0),
          currentDateTime: DateTime(2020, 3, 30, 15, 30, 0),
        ),
        const AgeResult(
          years: 0,
          months: 1,
          days: 30,
          hours: 5,
          minutes: 30,
          seconds: 0,
        ),
      );
    });

    test('handles month-end to shorter month transition', () {
      expect(
        service.calculate(
          birthDateTime: DateTime(2023, 1, 31, 0, 0, 0),
          currentDateTime: DateTime(2023, 2, 28, 0, 0, 0),
        ),
        const AgeResult(
          years: 0,
          months: 1,
          days: 0,
          hours: 0,
          minutes: 0,
          seconds: 0,
        ),
      );
    });

    test('throws when current is before birth', () {
      expect(
        () => service.calculate(
          birthDateTime: DateTime(2020, 5, 10),
          currentDateTime: DateTime(2020, 5, 9),
        ),
        throwsArgumentError,
      );
    });
  });
}
