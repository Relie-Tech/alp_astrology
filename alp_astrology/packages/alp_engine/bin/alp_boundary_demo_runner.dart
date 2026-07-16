import 'package:alp_engine/src/services/alp_boundary_engine.dart';
import '../test/support/alp_boundary_test_data.dart';
import 'package:flutter_test/flutter_test.dart';

/// Console demo for linear [AlpBoundaryEngine] boundaries.
///
/// Run from `packages/alp_engine`:
/// `flutter test bin/alp_boundary_demo_runner.dart`
void main() {
  test('print linear ALP boundary output', () async {
    final birth = DateTime(1999, 7, 16, 16, 24, 0);
    final event = DateTime(2026, 4, 19, 11, 42, 24);
    final lagna = alpReferenceJul1999Kettai4LagnaLongitude();
    const boundaryEngine = AlpBoundaryEngine();

    final epoch = boundaryEngine.buildJulianEpoch(
      birthLagnaLongitude: lagna,
      birthLocalDateTime: birth,
      latitude: alpReferenceJul1999Latitude,
      longitude: alpReferenceJul1999Longitude,
      timezoneOffsetHours: alpReferenceJul1999TimezoneOffsetHours,
    );

    final window = await boundaryEngine.calculateBoundaries(
      birthLagnaLongitude: lagna,
      epoch: epoch,
      eventLocalDateTime: event,
      birthDateTime: birth,
    );

    print('');
    print('========== Linear ALP pada window ==========');
    print('Birth            : $birth');
    print('Event            : $event');
    print('Pada             : ${window.padaStartLongitude}° → ${window.padaEndLongitude}°');
    print('Pada start       : ${window.startTime}');
    print('Pada end         : ${window.endTime}');
    print('Start clock      : ${_clock(window.startTime)}');
    print('End clock        : ${_clock(window.endTime)}');
    print('Elapsed          : ${window.elapsed}');
    print('Remaining        : ${window.remaining}');
    print('Pada span (days) : ${window.padaSpanSeconds / 86400}');
    print('');
    print('--- Rashi timeline chain ---');
    for (final slot in window.rashiTimeline) {
      print(
        'Pada ${slot.padaIndexInRashi}: '
        '${slot.startTime} → ${slot.endTime}',
      );
    }

    expect(window.startTime.isBefore(event), isTrue);
    expect(window.endTime.isAfter(event), isTrue);
    expect(window.padaSpanSeconds / 86400.0, closeTo(365, 2));
    expect(_clock(window.startTime), isNot(equals(_clock(window.endTime))));
    expect(window.endTime.isAfter(window.startTime), isTrue);
    for (var index = 0; index < window.rashiTimeline.length - 1; index++) {
      expect(
        window.rashiTimeline[index].endTime,
        window.rashiTimeline[index + 1].startTime,
      );
    }
  });
}

String _clock(DateTime moment) =>
    '${moment.hour.toString().padLeft(2, '0')}:'
    '${moment.minute.toString().padLeft(2, '0')}:'
    '${moment.second.toString().padLeft(2, '0')}';
