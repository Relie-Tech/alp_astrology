import 'package:alp_engine/alp_engine.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/mappers/alp_dasha_display_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AlpDashaDisplayMapper', () {
    test('formats six-level Tamil breadcrumb', () {
      const dashaEngine = AlpDashaEngine();
      final start = DateTime(2026, 6, 12, 9, 19, 29);
      final end = DateTime(2027, 7, 23, 5, 13, 25);
      final event = DateTime(2026, 6, 29, 17, 39, 59);

      final window = AlpTimeWindow(
        birthDateTime: DateTime(1974, 12, 26, 9, 20),
        eventDateTime: event,
        padaIndex: 0,
        padaIndexInRashi: 0,
        rashiIndex: 2,
        startTime: start,
        endTime: end,
        padaStartLongitude: 86.8097777778,
        padaEndLongitude: 90.1431111111,
        rashiStartTime: start,
        rashiEndTime: end,
        rashiStartLongitude: 60,
        rashiEndLongitude: 90,
        traversedArcseconds: 0,
        elapsed: const AlpDurationBreakdown(
          days: 17,
          hours: 8,
          minutes: 20,
          seconds: 30,
        ),
        remaining: const AlpDurationBreakdown(
          days: 388,
          hours: 0,
          minutes: 0,
          seconds: 0,
        ),
        rashiTimeline: const [],
      );

      final timeline = dashaEngine.generate(padaWindow: window);
      final lords = AlpDashaPathResolver.activeLordPath(
        timeline: timeline,
        moment: event,
        padaStartLongitude: window.padaStartLongitude,
      );

      expect(lords, hasLength(6));
      expect(lords.first, 'Jupiter');

      final path = AlpDashaDisplayMapper.pathValue(
        window: window,
        eventMoment: event,
        isEnglish: false,
      );

      expect(path.startsWith('குரு-1/'), isTrue);
      expect(path.split('/'), hasLength(6));
    });
  });
}
