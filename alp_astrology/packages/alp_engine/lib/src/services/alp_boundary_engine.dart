import '../exceptions/calculation_precision_exception.dart';
import '../models/age_result.dart';
import '../models/alp_calculation_config.dart';
import '../models/alp_boundary_constants.dart';
import '../models/alp_duration_breakdown.dart';
import '../models/alp_ephemeris_epoch.dart';
import '../models/alp_progression_result.dart';
import '../models/alp_rashi_pada_window.dart';
import '../models/alp_time_window.dart';
import '../utils/alp_timezone_handler.dart';
import '../utils/angle_utils.dart';
import '../utils/julian_day_converter.dart';
import '../utils/nakshatra_resolver.dart';
import 'age_calculation_service.dart';
import 'alp_progression_service.dart';
import 'alp_velocity_calculator.dart';

/// True ALP linear time-to-degree progression constants.
///
/// 30° per 9-pada rashi epoch; each nakshatra pada (3°20′) spans ~405 calendar days.
abstract final class AlpLinearProgression {
  /// Sidereal arc advanced per full 10-pada rashi epoch.
  static const double degreesPerRashiEpoch = 30.0;

  /// Mean tropical solar year (days).
  static const double tropicalYearDays = 365.2425;

  /// Pada duration in tropical years (10/9 ≈ 1.1111).
  static const double padaTropicalYears = 10 / 9;

  /// Calendar span of one nakshatra pada (3°20′ slot).
  static const double padaSpanDays = tropicalYearDays * padaTropicalYears;

  /// Calendar span of one 10-pada rashi epoch.
  static const double rashiEpochDays =
      padaSpanDays * AlpRashiConstants.padasPerRashi;

  /// ALP lagna progression rate (degrees per elapsed second from birth).
  static const double degreesPerSecond =
      AlpPadaConstants.spanDegrees / (padaSpanDays * 86400.0);

  /// Seconds required to traverse one sidereal degree on the ALP grid.
  static const double secondsPerDegree = 1.0 / degreesPerSecond;

  /// ALP lagna at [elapsedSeconds] after birth (always normalized 0–360°).
  static double longitudeAtElapsedSeconds({
    required double birthLagnaLongitude,
    required int elapsedSeconds,
  }) {
    return AngleUtils.normalizeLongitude(
      birthLagnaLongitude + elapsedSeconds * degreesPerSecond,
    );
  }

  /// Cumulative progression degrees from birth through [elapsedSeconds].
  static double progressionDegreesAtElapsedSeconds(int elapsedSeconds) {
    return elapsedSeconds * degreesPerSecond;
  }

  /// Wall-clock instant when cumulative progression from birth equals [progressionDegrees].
  ///
  /// Elapsed seconds are anchored on the UTC timeline and mapped back to
  /// [AlpBoundaryConstants.displayTimezoneId] civil time (for example IST).
  static DateTime timeAtProgressionDegrees({
    required DateTime birthDateTime,
    required double progressionDegrees,
  }) {
    final elapsedSeconds = (progressionDegrees / degreesPerSecond).round();
    return AlpTimezoneHandler.localFromBirthUtcAnchor(
      birthLocal: birthDateTime,
      elapsedSecondsFromBirth: elapsedSeconds,
    );
  }

  /// Crossing time for [boundaryLongitude] using forward arc from boundary to
  /// [currentLongitude], anchored to [totalProgressionDegreesAtEvent].
  ///
  /// Never uses raw `target - birthLagna` subtraction (which breaks across 0°).
  static DateTime crossingTimeAtOrBeforeEvent({
    required DateTime birthDateTime,
    required double totalProgressionDegreesAtEvent,
    required double boundaryLongitude,
    required double currentLongitude,
  }) {
    final arcInside = AlpVelocityCalculator.forwardArcDegrees(
      fromLongitude: boundaryLongitude,
      toLongitude: currentLongitude,
    );
    final progressionAtBoundary = totalProgressionDegreesAtEvent - arcInside;
    return timeAtProgressionDegrees(
      birthDateTime: birthDateTime,
      progressionDegrees: progressionAtBoundary,
    );
  }

  /// Crossing time for [boundaryLongitude] strictly after [afterProgressionDegrees].
  static DateTime crossingTimeAfterProgression({
    required DateTime birthDateTime,
    required double afterProgressionDegrees,
    required double boundaryLongitude,
    required double referenceLongitude,
  }) {
    final arcNeeded = AlpVelocityCalculator.forwardArcDegrees(
      fromLongitude: referenceLongitude,
      toLongitude: boundaryLongitude,
    );
    if (arcNeeded <= 0) {
      return timeAtProgressionDegrees(
        birthDateTime: birthDateTime,
        progressionDegrees: afterProgressionDegrees + 1e-9,
      );
    }
    return timeAtProgressionDegrees(
      birthDateTime: birthDateTime,
      progressionDegrees: afterProgressionDegrees + arcNeeded,
    );
  }
}

/// Immutable ALP boundary engine — user birth lagna is injected per calculation.
///
/// - [birthLagnaLongitude] is supplied at call time and treated as final inside
///   each method; the engine never re-fetches or overrides it from Swiss Ephemeris.
/// - ALP progression follows inventor calendar-age vikalai (3°/year, 15′/month,
///   30″/day, 1.25 vikalai/hour) via [AlpProgressionService] — profile-agnostic.
/// - Boundary clock times use the 108 nakshatra-pada grid (3°20′ per pada,
///   1 year 1 month 10 days per pada at 3°/year progression).
class AlpBoundaryEngine {
  /// Creates [AlpBoundaryEngine] with optional ayanamsa policy [config].
  const AlpBoundaryEngine({
    this.config = const AlpCalculationConfig(),
  });

  /// Ayanamsa and display policy (birth lagna is not stored here).
  final AlpCalculationConfig config;

  /// Maximum allowed drift between user and ephemeris lagna (degrees).
  static const double precisionToleranceDegrees = 0.0001;

  /// Optional audit: compares user [inputLagnaLongitude] against an external
  /// ephemeris value. Does not affect ALP calculation — user input always wins.
  ///
  /// Throws [CalculationPrecisionException] when the shortest-arc delta exceeds
  /// [precisionToleranceDegrees].
  void checkPrecisionDrift({
    required double inputLagnaLongitude,
    required double calculatedLagnaLongitude,
  }) {
    _assertFiniteBirthLagna(inputLagnaLongitude);
    final delta = _shortestArcDeltaDegrees(
      inputLagnaLongitude,
      calculatedLagnaLongitude,
    );
    if (delta > precisionToleranceDegrees) {
      throw CalculationPrecisionException(
        inputLagnaLongitude: inputLagnaLongitude,
        calculatedLagnaLongitude: calculatedLagnaLongitude,
        deltaDegrees: delta,
        toleranceDegrees: precisionToleranceDegrees,
      );
    }
  }

  /// Computes calendar-age ALP progression at [eventLocalDateTime].
  ///
  /// [birthLagnaLongitude] is the absolute source of truth and remains immutable
  /// for the duration of this call.
  AlpProgressionResult calculateProgression({
    required double birthLagnaLongitude,
    required DateTime birthDateTime,
    required DateTime eventLocalDateTime,
  }) {
    _assertFiniteBirthLagna(birthLagnaLongitude);
    final fixedBirthLagna = birthLagnaLongitude;

    final progressionAtEvent = AlpProgressionService.progressionDegreesBetween(
      birthDateTime: birthDateTime,
      moment: eventLocalDateTime,
    );
    final alpCurrentLongitude = AlpProgressionService.alpLongitudeAt(
      birthLagnaLongitude: fixedBirthLagna,
      birthDateTime: birthDateTime,
      moment: eventLocalDateTime,
    );

    final elapsedSeconds = AlpTimezoneHandler.elapsedSecondsBetween(
      birthLocal: birthDateTime,
      eventLocal: eventLocalDateTime,
    );

    return AlpProgressionResult(
      birthLagnaLongitude: fixedBirthLagna,
      birthDateTime: birthDateTime,
      eventLocalDateTime: eventLocalDateTime,
      elapsedSeconds: elapsedSeconds,
      alpCurrentLongitude: alpCurrentLongitude,
      progressionDegrees: progressionAtEvent,
    );
  }

  /// Builds an [AlpEphemerisEpoch] using the user-supplied [birthLagnaLongitude].
  ///
  /// Does not call Swiss Ephemeris to derive lagna — the injected value is stored
  /// verbatim as the epoch anchor.
  AlpEphemerisEpoch buildJulianEpoch({
    required double birthLagnaLongitude,
    required DateTime birthLocalDateTime,
    required double latitude,
    required double longitude,
    required double timezoneOffsetHours,
  }) {
    _assertFiniteBirthLagna(birthLagnaLongitude);
    final offsetHours = AlpBoundaryConstants.displayTimezoneOffsetHours;
    final birthUtc = AlpTimezoneHandler.localToUtc(birthLocalDateTime);
    return AlpEphemerisEpoch(
      epochJulianDayUt: JulianDayConverter.julianDayUtFromUtc(birthUtc),
      epochAlpLagnaLongitude: birthLagnaLongitude,
      latitude: latitude,
      longitude: longitude,
      timezoneOffsetHours: offsetHours,
      epochLocalDateTime: birthLocalDateTime,
    );
  }

  /// Computes active pada/rashi windows for [eventLocalDateTime].
  Future<AlpTimeWindow> calculateBoundaries({
    required double birthLagnaLongitude,
    required AlpEphemerisEpoch epoch,
    required DateTime eventLocalDateTime,
    DateTime? birthDateTime,
  }) {
    return Future.value(
      calculateBoundariesSync(
        birthLagnaLongitude: birthLagnaLongitude,
        birthDateTime: birthDateTime ?? epoch.epochLocalDateTime!,
        eventLocalDateTime: eventLocalDateTime,
      ),
    );
  }

  /// Synchronous ALP boundary calculation using injected [birthLagnaLongitude].
  AlpTimeWindow calculateBoundariesSync({
    required double birthLagnaLongitude,
    required DateTime birthDateTime,
    required DateTime eventLocalDateTime,
  }) {
    _assertInvariants();
    const ageService = AgeCalculationService();

    final progression = calculateProgression(
      birthLagnaLongitude: birthLagnaLongitude,
      birthDateTime: birthDateTime,
      eventLocalDateTime: eventLocalDateTime,
    );

    final alpCurrentLongitude = progression.alpCurrentLongitude;
    final progressionAtEvent = progression.progressionDegrees;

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

    final padaStartTime = AlpProgressionService.momentAtProgressionDegrees(
      birthDateTime: birthDateTime,
      progressionDegrees: progressionAtPadaStart,
    );
    final padaEndTime = AlpProgressionService.momentAtProgressionDegrees(
      birthDateTime: birthDateTime,
      progressionDegrees: progressionAtPadaEnd,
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

  void _assertInvariants() {
    assert(AlpPadaConstants.padasPerCircle * AlpPadaConstants.spanDegrees == 360);
    assert(
      AlpRashiConstants.padasPerRashi * AlpPadaConstants.spanDegrees ==
          AlpRashiConstants.spanDegrees,
    );
  }

  int _rashiIndex(double normalizedLongitude) {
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

      final startTime = AlpProgressionService.momentAtProgressionDegrees(
        birthDateTime: birthDateTime,
        progressionDegrees: startProgression,
      );
      final endTime = AlpProgressionService.momentAtProgressionDegrees(
        birthDateTime: birthDateTime,
        progressionDegrees: endProgression,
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

  static double _shortestArcDeltaDegrees(double from, double to) {
    final normalizedFrom = AngleUtils.normalizeLongitude(from);
    final normalizedTo = AngleUtils.normalizeLongitude(to);
    final delta = (normalizedTo - normalizedFrom).abs() % 360;
    return delta > 180 ? 360 - delta : delta;
  }
}
