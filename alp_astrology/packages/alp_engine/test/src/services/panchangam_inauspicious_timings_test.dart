import 'package:alp_engine/src/models/panchangam_day_result.dart';
import 'package:alp_engine/src/models/rise_set_times.dart';
import 'package:alp_engine/src/utils/panchanga_constants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PanchangaConstants inauspicious segments', () {
    test('rahu and gulikai never share the same weekday segment', () {
      for (final weekday in const [
        DateTime.monday,
        DateTime.tuesday,
        DateTime.wednesday,
        DateTime.thursday,
        DateTime.friday,
        DateTime.saturday,
        DateTime.sunday,
      ]) {
        expect(
          PanchangaConstants.rahuKalamPart[weekday],
          isNot(PanchangaConstants.gulikaiPart[weekday]),
          reason: 'Weekday $weekday should not overlap Rahu and Gulikai',
        );
      }
    });

    test('wednesday gulikai is immediately before rahu kaalam', () {
      expect(PanchangaConstants.gulikaiPart[DateTime.wednesday], 4);
      expect(PanchangaConstants.rahuKalamPart[DateTime.wednesday], 5);
    });
  });

  group('inauspicious time ranges', () {
    test('wednesday gulikai ends when rahu kaalam starts', () {
      final riseSet = RiseSetTimes(
        sunrise: DateTime(2026, 6, 24, 5, 44, 26),
        sunset: DateTime(2026, 6, 24, 18, 37, 58),
        nextSunrise: DateTime(2026, 6, 25, 5, 44, 30),
      );

      final gulikai = _segmentRange(
        riseSet,
        DateTime.wednesday,
        PanchangaConstants.gulikaiPart,
      );
      final rahu = _segmentRange(
        riseSet,
        DateTime.wednesday,
        PanchangaConstants.rahuKalamPart,
      );
      final yamagandam = _segmentRange(
        riseSet,
        DateTime.wednesday,
        PanchangaConstants.yamagandamPart,
      );

      expect(gulikai.end, rahu.start);
      expect(yamagandam.end.isBefore(gulikai.start), isTrue);
      expect(rahu.start, isNot(equals(gulikai.start)));
    });
  });
}

PanchangamTimeRange _segmentRange(
  RiseSetTimes riseSet,
  int weekday,
  Map<int, int> partTable,
) {
  final part = partTable[weekday] ?? 1;
  final dayDuration = riseSet.sunset.difference(riseSet.sunrise);
  final partDuration = Duration(
    microseconds: dayDuration.inMicroseconds ~/ 8,
  );
  final start = riseSet.sunrise.add(partDuration * (part - 1));
  final end = riseSet.sunrise.add(partDuration * part);
  return PanchangamTimeRange(start: start, end: end);
}
