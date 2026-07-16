import '../models/age_result.dart';
import '../models/alp_calibration.dart';
import '../models/alp_duration_breakdown.dart';
import '../models/alp_rashi_pada_window.dart';
import '../models/alp_time_window.dart';
import '../utils/angle_utils.dart';
import '../utils/nakshatra_resolver.dart';
import 'age_calculation_service.dart';
import 'alp_boundary_engine.dart';
import 'alp_linear_vikalai_clock.dart';
import 'alp_progression_service.dart';
import 'alp_velocity_calculator.dart';

/// ALP boundary windows with **linear vikalai clock** boundary times.
///
/// Identical pada/rashi geometry and forward progression to [AlpBoundaryEngine],
/// but converts progression degrees → [DateTime] via [AlpLinearVikalaiClock]
/// instead of calendar-age bucket inversion ([AlpProgressionService.momentAtProgressionDegrees]).
class AlpLinearBoundaryTimeEngine {
  /// Creates [AlpLinearBoundaryTimeEngine].
  const AlpLinearBoundaryTimeEngine({
    this.calibration = AlpLinearVikalaiClock.defaultCalibration,
  });

  /// Vikalai clock calibration for boundary time mapping.
  final AlpProgressionCalibration calibration;

  /// Synchronous ALP boundary calculation using linear vikalai clock times.
  AlpTimeWindow calculateBoundariesSync({
    required double birthLagnaLongitude,
    required DateTime birthDateTime,
    required DateTime eventLocalDateTime,
  }) {
    _assertFiniteBirthLagna(birthLagnaLongitude);
    _assertInvariants();

    const ageService = AgeCalculationService();

    final progressionAtEvent = AlpProgressionService.progressionDegreesBetween(
      birthDateTime: birthDateTime,
      moment: eventLocalDateTime,
      calibration: calibration,
    );
    final alpCurrentLongitude = AlpProgressionService.alpLongitudeAt(
      birthLagnaLongitude: birthLagnaLongitude,
      birthDateTime: birthDateTime,
      moment: eventLocalDateTime,
      calibration: calibration,
    );

    final activeNakshatra = NakshatraResolver.resolve(alpCurrentLongitude);
    final padaStartLongitude = NakshatraResolver.padaStartLongitude(
      nakshatraIndex: activeNakshatra.index,
      pada: activeNakshatra.pada,
    );
    final padaEndLongitude = NakshatraResolver.padaEndLongitude(
      nakshatraIndex: activeNakshatra.index,
      pada: activeNakshatra.pada,
    );

    final normalizedPadaIndex = alpGlobalPadaIndex(alpCurrentLongitude);
    final rashiIndex = _rashiIndex(alpCurrentLongitude);
    final padaIndexInRashi =
        normalizedPadaIndex - rashiIndex * AlpRashiConstants.padasPerRashi;

    final progressionAtPadaStart = progressionAtEvent -
        AlpVelocityCalculator.forwardArcDegrees(
          fromLongitude: padaStartLongitude,
          toLongitude: alpCurrentLongitude,
        );
    final progressionAtPadaEnd =
        progressionAtPadaStart + AlpPadaConstants.spanDegrees;

    final padaStartTime = AlpLinearVikalaiClock.momentAtProgressionDegrees(
      birthDateTime: birthDateTime,
      progressionDegrees: progressionAtPadaStart,
      calibration: calibration,
    );
    final padaEndTime = AlpLinearVikalaiClock.momentAtProgressionDegrees(
      birthDateTime: birthDateTime,
      progressionDegrees: progressionAtPadaEnd,
      calibration: calibration,
    );

    final rashiStartLongitude = rashiIndex * AlpRashiConstants.spanDegrees;
    final rashiEndLongitude = AngleUtils.normalizeLongitude(
      rashiStartLongitude + AlpRashiConstants.spanDegrees,
    );

    final rashiTimeline = _buildRashiTimeline(
      birthDateTime: birthDateTime,
      progressionAtActivePadaStart: progressionAtPadaStart,
      rashiIndex: rashiIndex,
      activePadaIndexInRashi: padaIndexInRashi,
    );

    final traversedArcseconds = AlpVelocityCalculator.forwardArcDegrees(
      fromLongitude: padaStartLongitude,
      toLongitude: alpCurrentLongitude,
    ) * 3600;

    const zeroAge = AgeResult(
      years: 0,
      months: 0,
      days: 0,
      hours: 0,
      minutes: 0,
      seconds: 0,
    );
    final elapsed = padaStartTime.isBefore(eventLocalDateTime)
        ? ageService.calculate(
            birthDateTime: padaStartTime,
            currentDateTime: eventLocalDateTime,
          )
        : zeroAge;
    final remaining = padaEndTime.isAfter(eventLocalDateTime)
        ? ageService.calculate(
            birthDateTime: eventLocalDateTime,
            currentDateTime: padaEndTime,
          )
        : zeroAge;

    return AlpTimeWindow(
      birthDateTime: birthDateTime,
      eventDateTime: eventLocalDateTime,
      padaIndex: normalizedPadaIndex,
      padaIndexInRashi: padaIndexInRashi,
      rashiIndex: rashiIndex,
      startTime: padaStartTime,
      endTime: padaEndTime,
      padaStartLongitude: padaStartLongitude,
      padaEndLongitude: padaEndLongitude,
      rashiStartTime: rashiTimeline.first.startTime,
      rashiEndTime: rashiTimeline.last.endTime,
      rashiStartLongitude: rashiStartLongitude,
      rashiEndLongitude: rashiEndLongitude,
      traversedArcseconds: traversedArcseconds,
      elapsed: AlpDurationBreakdown(
        days: elapsed.days,
        hours: elapsed.hours,
        minutes: elapsed.minutes,
        seconds: elapsed.seconds,
      ),
      remaining: AlpDurationBreakdown(
        days: remaining.days,
        hours: remaining.hours,
        minutes: remaining.minutes,
        seconds: remaining.seconds,
      ),
      rashiTimeline: rashiTimeline,
    );
  }

  static void _assertFiniteBirthLagna(double birthLagnaLongitude) {
    if (!birthLagnaLongitude.isFinite) {
      throw ArgumentError.value(
        birthLagnaLongitude,
        'birthLagnaLongitude',
        'Must be a finite degree value.',
      );
    }
  }

  static void _assertInvariants() {
    assert(AlpPadaConstants.padasPerCircle * AlpPadaConstants.spanDegrees == 360);
    assert(
      AlpRashiConstants.padasPerRashi * AlpPadaConstants.spanDegrees ==
          AlpRashiConstants.spanDegrees,
    );
  }

  static int _rashiIndex(double normalizedLongitude) {
    return (normalizedLongitude / AlpRashiConstants.spanDegrees).floor() % 12;
  }

  List<AlpRashiPadaWindow> _buildRashiTimeline({
    required DateTime birthDateTime,
    required double progressionAtActivePadaStart,
    required int rashiIndex,
    required int activePadaIndexInRashi,
  }) {
    final firstGlobalPada = rashiIndex * AlpRashiConstants.padasPerRashi;
    final timeline = <AlpRashiPadaWindow>[];

    for (var padaInRashi = 0;
        padaInRashi < AlpRashiConstants.padasPerRashi;
        padaInRashi++) {
      final globalPadaIndex = firstGlobalPada + padaInRashi;
      final padaOffsetFromActive = padaInRashi - activePadaIndexInRashi;
      final startProgression = progressionAtActivePadaStart +
          padaOffsetFromActive * AlpPadaConstants.spanDegrees;
      final endProgression = startProgression + AlpPadaConstants.spanDegrees;

      final startTime = AlpLinearVikalaiClock.momentAtProgressionDegrees(
        birthDateTime: birthDateTime,
        progressionDegrees: startProgression,
        calibration: calibration,
      );
      final endTime = AlpLinearVikalaiClock.momentAtProgressionDegrees(
        birthDateTime: birthDateTime,
        progressionDegrees: endProgression,
        calibration: calibration,
      );

      timeline.add(
        AlpRashiPadaWindow(
          padaIndexInRashi: padaInRashi,
          globalPadaIndex: globalPadaIndex,
          startTime: startTime,
          endTime: endTime,
          startLongitude: alpPadaStartLongitude(globalPadaIndex),
          endLongitude: alpPadaEndLongitude(globalPadaIndex),
          isActiveAtBirth: padaInRashi == activePadaIndexInRashi,
        ),
      );
    }

    return timeline;
  }
}

/// Side-by-side comparison of bucket vs linear boundary engines.
abstract final class AlpLinearBoundaryTimeComparison {
  /// Compares bucket ([AlpBoundaryEngine]) vs linear window outputs.
  static AlpBoundaryEngineComparisonResult compare({
    required AlpTimeWindow bucketWindow,
    required AlpTimeWindow linearWindow,
  }) {
    return AlpBoundaryEngineComparisonResult(
      bucketStartTime: bucketWindow.startTime,
      linearStartTime: linearWindow.startTime,
      startTimeDeltaSeconds: bucketWindow.startTime
          .difference(linearWindow.startTime)
          .inSeconds,
      bucketEndTime: bucketWindow.endTime,
      linearEndTime: linearWindow.endTime,
      endTimeDeltaSeconds:
          bucketWindow.endTime.difference(linearWindow.endTime).inSeconds,
      bucketPadaSpanSeconds: bucketWindow.padaSpanSeconds,
      linearPadaSpanSeconds: linearWindow.padaSpanSeconds,
      padaSpanDeltaSeconds:
          bucketWindow.padaSpanSeconds - linearWindow.padaSpanSeconds,
    );
  }

  /// Pada-start shift (seconds) per +1″ birth lagna step for each engine.
  static AlpArcsecondStepComparison arcsecondStepShifts({
    required double birthLagnaLongitude,
    required DateTime birthDateTime,
    required DateTime eventLocalDateTime,
    int arcsecondSteps = 5,
    AlpProgressionCalibration calibration =
        AlpLinearVikalaiClock.defaultCalibration,
  }) {
    const bucketEngine = AlpBoundaryEngine();
    final linearEngine = AlpLinearBoundaryTimeEngine(calibration: calibration);
    const stepDegrees = 1 / 3600;

    final bucketShifts = <int>[];
    final linearShifts = <int>[];

    var lagna = birthLagnaLongitude;
    var previousBucketStart = bucketEngine.calculateBoundariesSync(
      birthLagnaLongitude: lagna,
      birthDateTime: birthDateTime,
      eventLocalDateTime: eventLocalDateTime,
    ).startTime;
    var previousLinearStart = linearEngine.calculateBoundariesSync(
      birthLagnaLongitude: lagna,
      birthDateTime: birthDateTime,
      eventLocalDateTime: eventLocalDateTime,
    ).startTime;

    for (var i = 0; i < arcsecondSteps; i++) {
      lagna += stepDegrees;
      final bucketStart = bucketEngine.calculateBoundariesSync(
        birthLagnaLongitude: lagna,
        birthDateTime: birthDateTime,
        eventLocalDateTime: eventLocalDateTime,
      ).startTime;
      final linearStart = linearEngine.calculateBoundariesSync(
        birthLagnaLongitude: lagna,
        birthDateTime: birthDateTime,
        eventLocalDateTime: eventLocalDateTime,
      ).startTime;

      bucketShifts.add(previousBucketStart.difference(bucketStart).inSeconds);
      linearShifts.add(previousLinearStart.difference(linearStart).inSeconds);

      previousBucketStart = bucketStart;
      previousLinearStart = linearStart;
    }

    return AlpArcsecondStepComparison(
      bucketShiftsSeconds: bucketShifts,
      linearShiftsSeconds: linearShifts,
      expectedLinearShiftSeconds:
          AlpLinearVikalaiClock.secondsPerArcsecond(calibration: calibration)
              .round(),
    );
  }
}

/// Immutable diff between bucket and linear boundary outputs.
class AlpBoundaryEngineComparisonResult {
  /// Creates [AlpBoundaryEngineComparisonResult].
  const AlpBoundaryEngineComparisonResult({
    required this.bucketStartTime,
    required this.linearStartTime,
    required this.startTimeDeltaSeconds,
    required this.bucketEndTime,
    required this.linearEndTime,
    required this.endTimeDeltaSeconds,
    required this.bucketPadaSpanSeconds,
    required this.linearPadaSpanSeconds,
    required this.padaSpanDeltaSeconds,
  });

  /// Active pada start from bucket engine.
  final DateTime bucketStartTime;

  /// Active pada start from linear engine.
  final DateTime linearStartTime;

  /// `bucketStartTime - linearStartTime` in seconds.
  final int startTimeDeltaSeconds;

  /// Active pada end from bucket engine.
  final DateTime bucketEndTime;

  /// Active pada end from linear engine.
  final DateTime linearEndTime;

  /// `bucketEndTime - linearEndTime` in seconds.
  final int endTimeDeltaSeconds;

  /// Pada span from bucket engine.
  final int bucketPadaSpanSeconds;

  /// Pada span from linear engine.
  final int linearPadaSpanSeconds;

  /// Difference in pada span (seconds).
  final int padaSpanDeltaSeconds;

  @override
  String toString() {
    return 'AlpBoundaryEngineComparisonResult('
        'startΔ=${startTimeDeltaSeconds}s, '
        'endΔ=${endTimeDeltaSeconds}s, '
        'padaSpanΔ=${padaSpanDeltaSeconds}s, '
        'bucketStart=$bucketStartTime, '
        'linearStart=$linearStartTime)';
  }
}

/// Per-step pada-start shifts when birth lagna advances 1″ at a time.
class AlpArcsecondStepComparison {
  /// Creates [AlpArcsecondStepComparison].
  const AlpArcsecondStepComparison({
    required this.bucketShiftsSeconds,
    required this.linearShiftsSeconds,
    required this.expectedLinearShiftSeconds,
  });

  /// Bucket engine shifts per +1″ lagna step.
  final List<int> bucketShiftsSeconds;

  /// Linear engine shifts per +1″ lagna step.
  final List<int> linearShiftsSeconds;

  /// Legacy constant (2922 s = 48m 42s at default calibration).
  final int expectedLinearShiftSeconds;

  @override
  String toString() {
    return 'AlpArcsecondStepComparison('
        'bucket=$bucketShiftsSeconds, '
        'linear=$linearShiftsSeconds, '
        'expected=$expectedLinearShiftSeconds)';
  }
}
