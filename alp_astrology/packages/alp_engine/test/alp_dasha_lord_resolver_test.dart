import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AlpDashaLordResolver', () {
    test('assigns lords to every block in the pada tree', () {
      const dashaEngine = AlpDashaEngine();
      final start = DateTime(2026, 1, 1, 12, 0, 0);
      final end = start.add(const Duration(days: 405));

      final timeline = dashaEngine.generate(
        padaWindow: _window(
          start: start,
          end: end,
          padaStartLongitude: 86.0,
        ),
      );

      final lords = AlpDashaLordResolver.lordsByBlock(
        timeline: timeline,
        padaStartLongitude: 86.0,
      );

      expect(lords[timeline.root], 'Jupiter');
      expect(lords.length, greaterThan(9));
      expect(
        lords[timeline.root.children.first],
        'Jupiter',
      );
    });

    test('activeBlockChain walks from pada to active deham', () {
      const dashaEngine = AlpDashaEngine();
      final start = DateTime(2026, 1, 1, 12, 0, 0);
      final end = start.add(const Duration(days: 405));
      final event = start.add(const Duration(days: 46, hours: 3));

      final timeline = dashaEngine.generate(
        padaWindow: _window(
          start: start,
          end: end,
          padaStartLongitude: 86.0,
        ),
      );

      final chain = AlpDashaLordResolver.activeBlockChain(
        timeline: timeline,
        moment: event,
      );

      expect(chain.first.level, AlpDashaLevel.pada);
      expect(chain.length, greaterThan(2));
      final last = chain.last;
      expect(!event.isBefore(last.startTime), isTrue);
      expect(event.isBefore(last.endTime), isTrue);
    });
  });
}

AlpTimeWindow _window({
  required DateTime start,
  required DateTime end,
  required double padaStartLongitude,
}) {
  return AlpTimeWindow(
    birthDateTime: start,
    eventDateTime: start,
    padaIndex: 0,
    padaIndexInRashi: 0,
    rashiIndex: 2,
    startTime: start,
    endTime: end,
    padaStartLongitude: padaStartLongitude,
    padaEndLongitude: padaStartLongitude + 3.333333,
    rashiStartTime: start,
    rashiEndTime: end,
    rashiStartLongitude: 60,
    rashiEndLongitude: 90,
    traversedArcseconds: 0,
    elapsed: const AlpDurationBreakdown(
      days: 0,
      hours: 0,
      minutes: 0,
      seconds: 0,
    ),
    remaining: const AlpDurationBreakdown(
      days: 405,
      hours: 0,
      minutes: 0,
      seconds: 0,
    ),
    rashiTimeline: const [],
  );
}
