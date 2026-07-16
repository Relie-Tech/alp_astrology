import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const bucketEngine = AlpBoundaryEngine();
  const linearEngine = AlpLinearBoundaryTimeEngine();

  group('AlpLinearBoundaryTimeEngine vs AlpBoundaryEngine', () {
    final birth = DateTime(1974, 12, 26, 9, 20, 0);
    final event = DateTime(2026, 7, 2, 9, 17, 59);
    const birthLagna = 270 + 22 + 16 / 60 + 59 / 3600;

    test('Thiruvarur — compare active pada boundary times', () {
      final bucket = bucketEngine.calculateBoundariesSync(
        birthLagnaLongitude: birthLagna,
        birthDateTime: birth,
        eventLocalDateTime: event,
      );
      final linear = linearEngine.calculateBoundariesSync(
        birthLagnaLongitude: birthLagna,
        birthDateTime: birth,
        eventLocalDateTime: event,
      );

      final diff = AlpLinearBoundaryTimeComparison.compare(
        bucketWindow: bucket,
        linearWindow: linear,
      );

      // Geometry matches; only clock mapping differs.
      expect(linear.padaIndex, bucket.padaIndex);
      expect(linear.rashiIndex, bucket.rashiIndex);
      expect(linear.padaStartLongitude, bucket.padaStartLongitude);

      print('=== Thiruvarur boundary comparison ===');
      print('Bucket pada start: ${bucket.startTime}');
      print('Linear pada start: ${linear.startTime}');
      print('Start delta (bucket-linear): ${diff.startTimeDeltaSeconds}s');
      print('Bucket pada end:   ${bucket.endTime}');
      print('Linear pada end:   ${linear.endTime}');
      print('End delta (bucket-linear): ${diff.endTimeDeltaSeconds}s');
      print('Bucket pada span: ${diff.bucketPadaSpanSeconds}s');
      print('Linear pada span: ${diff.linearPadaSpanSeconds}s');
      print(diff);
    });

    test('linear vikalai clock — constant 2922s per 1″ lagna step', () {
      const expectedSeconds = 2922; // 48m 42s

      expect(
        AlpLinearVikalaiClock.secondsPerArcsecond().round(),
        expectedSeconds,
      );

      final steps = AlpLinearBoundaryTimeComparison.arcsecondStepShifts(
        birthLagnaLongitude: birthLagna,
        birthDateTime: birth,
        eventLocalDateTime: event,
        arcsecondSteps: 8,
      );

      print('=== 1″ lagna step intervals ===');
      print('Expected linear: ${steps.expectedLinearShiftSeconds}s (48m 42s)');
      print('Linear shifts:   ${steps.linearShiftsSeconds}');
      print('Bucket shifts:   ${steps.bucketShiftsSeconds}');

      for (final shift in steps.linearShiftsSeconds) {
        expect(shift, expectedSeconds);
      }

      // Bucket engine should show variation (not all exactly 2922).
      final bucketUnique = steps.bucketShiftsSeconds.toSet();
      expect(bucketUnique.length, greaterThan(1));
    });

    test('linear progression inverse is symmetric for small arcs', () {
      const progression = 152.05;
      final t = AlpLinearVikalaiClock.momentAtProgressionDegrees(
        birthDateTime: birth,
        progressionDegrees: progression,
      );
      final tPlusOneArcsec = AlpLinearVikalaiClock.momentAtProgressionDegrees(
        birthDateTime: birth,
        progressionDegrees: progression - 1 / 3600,
      );

      final delta = t.difference(tPlusOneArcsec).inSeconds;
      expect(delta, 2922);
    });
  });
}
