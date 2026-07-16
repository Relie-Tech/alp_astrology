import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const engine = AlpBoundaryEngine();

  group('ALP pada boundary calendar-age progression', () {
    test('Dec-1974 — pada start/end come from momentAtProgressionDegrees', () {
      final birth = DateTime(1974, 12, 26, 9, 20, 0);
      final event = DateTime(2026, 7, 1, 9, 35, 0);
      const birthLagna = 270 + 22 + 16 / 60 + 59 / 3600;

      final window = engine.calculateBoundariesSync(
        birthLagnaLongitude: birthLagna,
        birthDateTime: birth,
        eventLocalDateTime: event,
      );

      expect(window.startTime, isNot(equals(window.endTime)));
      expect(window.startTime.year, 2026);
      expect(window.startTime.month, 6);
      expect(window.startTime.day, closeTo(11, 1));
      expect(window.endTime.isAfter(window.startTime), isTrue);
    });

    test('pada start time does not depend on event clock when inside same pada', () {
      final birth = DateTime(1974, 12, 26, 9, 20, 0);
      const birthLagna = 270 + 22 + 16 / 60 + 59 / 3600;

      final morning = engine.calculateBoundariesSync(
        birthLagnaLongitude: birthLagna,
        birthDateTime: birth,
        eventLocalDateTime: DateTime(2026, 6, 15, 8, 0, 0),
      );
      final evening = engine.calculateBoundariesSync(
        birthLagnaLongitude: birthLagna,
        birthDateTime: birth,
        eventLocalDateTime: DateTime(2026, 6, 15, 23, 59, 59),
      );

      expect(morning.startTime, evening.startTime);
      expect(morning.endTime, evening.endTime);
    });

    test('reverse pada chain uses calendar-age momentAtProgressionDegrees', () {
      final birth = DateTime(1974, 12, 26, 9, 20, 0);
      const birthLagna = 270 + 22 + 16 / 60 + 59 / 3600;
      const shravana = 21;

      final times = <DateTime>[
        for (var pada = 4; pada >= 1; pada--)
          AlpProgressionService.momentAtProgressionDegrees(
            birthDateTime: birth,
            progressionDegrees: -AlpVelocityCalculator.forwardArcDegrees(
              fromLongitude: NakshatraResolver.padaStartLongitude(
                nakshatraIndex: shravana,
                pada: pada,
              ),
              toLongitude: birthLagna,
            ),
          ),
      ];

      expect(times.first.year, 1974);
      expect(times.first.month, 3);
      expect(times.first.day, 22);
      for (var i = 1; i < times.length; i++) {
        expect(times[i].isBefore(times[i - 1]), isTrue);
      }
    });

    test('momentAtProgressionDegrees(0) returns birth instant', () {
      final birth = DateTime(2026, 6, 30, 17, 15, 0);
      expect(
        AlpProgressionService.momentAtProgressionDegrees(
          birthDateTime: birth,
          progressionDegrees: 0,
        ),
        birth,
      );
    });
  });
}
