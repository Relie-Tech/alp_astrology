import 'package:alp_engine/src/models/alp_duration_breakdown.dart';
import 'package:alp_engine/src/models/alp_time_window.dart';
import 'package:alp_engine/src/services/alp_dasha_engine.dart';
import 'package:alp_engine/src/services/alp_dasha_path_resolver.dart';
import 'package:alp_engine/src/utils/alp_dasha_lord_cycle.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AlpDashaPathResolver', () {
    test('returns six nested lords from pada nakshatra anchor', () {
      const dashaEngine = AlpDashaEngine();
      final start = DateTime(2026, 1, 1, 12, 0, 0);
      final end = start.add(const Duration(days: 405));
      final event = start.add(const Duration(days: 46));

      final timeline = dashaEngine.generate(
        padaWindow: _window(
          start: start,
          end: end,
          padaStartLongitude: 86.0,
        ),
      );

      final lords = AlpDashaPathResolver.activeLordPath(
        timeline: timeline,
        moment: event,
        padaStartLongitude: 86.0,
      );

      expect(lords, hasLength(6));
      expect(
        lords.first,
        AlpDashaLordCycle.rasiLordAtLongitude(86.0),
      );
      expect(lords.first, 'Mercury');
    });

    test('nests bhukti lord from pada nakshatra lord and sequence', () {
      const dashaEngine = AlpDashaEngine();
      final start = DateTime(2026, 1, 1, 12, 0, 0);
      final end = start.add(const Duration(days: 405));
      final event = start.add(const Duration(days: 1));

      final timeline = dashaEngine.generate(
        padaWindow: _window(
          start: start,
          end: end,
          padaStartLongitude: 86.0,
        ),
      );

      final lords = AlpDashaPathResolver.activeLordPath(
        timeline: timeline,
        moment: event,
        padaStartLongitude: 86.0,
      );

      expect(lords[1], 'Jupiter');
      expect(lords[2], 'Jupiter');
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
