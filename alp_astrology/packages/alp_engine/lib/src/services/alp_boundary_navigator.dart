import '../models/alp_time_window.dart';
import 'alp_boundary_engine.dart';
import 'alp_progression_service.dart';
import 'alp_velocity_calculator.dart';

/// Steps an event instant across ALP pada / rashi boundaries.
///
/// Uses age-bucket progression ([AlpProgressionService]) so the landed moment
/// actually changes the active pada/rashi label. Linear-clock `endTime ± 1s`
/// is **not** safe for navigation — that clock can disagree with the longitude
/// used for labels, leaving right-arrow taps stuck on the same pada.
abstract final class AlpBoundaryNavigator {
  /// One arcsecond into the adjacent segment (degrees).
  static const double epsilonDegrees = 1.0 / 3600.0;

  static const AlpBoundaryEngine _engine = AlpBoundaryEngine();

  /// Instant just after the current pada ends.
  static DateTime nextPadaMoment({
    required double birthLagnaLongitude,
    required DateTime birthDateTime,
    required DateTime eventMoment,
  }) {
    final bounds = _bounds(
      birthLagnaLongitude: birthLagnaLongitude,
      birthDateTime: birthDateTime,
      eventMoment: eventMoment,
    );
    return AlpProgressionService.momentAtProgressionDegrees(
      birthDateTime: birthDateTime,
      progressionDegrees: bounds.progressionAtPadaEnd + epsilonDegrees,
    );
  }

  /// Instant just before the current pada starts.
  static DateTime previousPadaMoment({
    required double birthLagnaLongitude,
    required DateTime birthDateTime,
    required DateTime eventMoment,
  }) {
    final bounds = _bounds(
      birthLagnaLongitude: birthLagnaLongitude,
      birthDateTime: birthDateTime,
      eventMoment: eventMoment,
    );
    return AlpProgressionService.momentAtProgressionDegrees(
      birthDateTime: birthDateTime,
      progressionDegrees: bounds.progressionAtPadaStart - epsilonDegrees,
    );
  }

  /// Instant just after the current rashi epoch ends.
  static DateTime nextRashiMoment({
    required double birthLagnaLongitude,
    required DateTime birthDateTime,
    required DateTime eventMoment,
  }) {
    final bounds = _bounds(
      birthLagnaLongitude: birthLagnaLongitude,
      birthDateTime: birthDateTime,
      eventMoment: eventMoment,
    );
    return AlpProgressionService.momentAtProgressionDegrees(
      birthDateTime: birthDateTime,
      progressionDegrees: bounds.progressionAtRashiEnd + epsilonDegrees,
    );
  }

  /// Instant just before the current rashi epoch starts.
  static DateTime previousRashiMoment({
    required double birthLagnaLongitude,
    required DateTime birthDateTime,
    required DateTime eventMoment,
  }) {
    final bounds = _bounds(
      birthLagnaLongitude: birthLagnaLongitude,
      birthDateTime: birthDateTime,
      eventMoment: eventMoment,
    );
    return AlpProgressionService.momentAtProgressionDegrees(
      birthDateTime: birthDateTime,
      progressionDegrees: bounds.progressionAtRashiStart - epsilonDegrees,
    );
  }

  static _ProgressionBounds _bounds({
    required double birthLagnaLongitude,
    required DateTime birthDateTime,
    required DateTime eventMoment,
  }) {
    final window = _engine.calculateBoundariesSync(
      birthLagnaLongitude: birthLagnaLongitude,
      birthDateTime: birthDateTime,
      eventLocalDateTime: eventMoment,
    );
    return _boundsFromWindow(
      window: window,
      birthLagnaLongitude: birthLagnaLongitude,
      birthDateTime: birthDateTime,
      eventMoment: eventMoment,
    );
  }

  static _ProgressionBounds _boundsFromWindow({
    required AlpTimeWindow window,
    required double birthLagnaLongitude,
    required DateTime birthDateTime,
    required DateTime eventMoment,
  }) {
    final progressionAtEvent = AlpProgressionService.progressionDegreesBetween(
      birthDateTime: birthDateTime,
      moment: eventMoment,
    );
    final alpLongitude = AlpProgressionService.alpLongitudeAt(
      birthLagnaLongitude: birthLagnaLongitude,
      birthDateTime: birthDateTime,
      moment: eventMoment,
    );
    final intoPada = AlpVelocityCalculator.forwardArcDegrees(
      fromLongitude: window.padaStartLongitude,
      toLongitude: alpLongitude,
    );
    final progressionAtPadaStart = progressionAtEvent - intoPada;
    final progressionAtPadaEnd =
        progressionAtPadaStart + AlpPadaConstants.spanDegrees;
    final progressionAtRashiStart = progressionAtPadaStart -
        window.padaIndexInRashi * AlpPadaConstants.spanDegrees;
    final progressionAtRashiEnd =
        progressionAtRashiStart + AlpRashiConstants.spanDegrees;

    return _ProgressionBounds(
      progressionAtPadaStart: progressionAtPadaStart,
      progressionAtPadaEnd: progressionAtPadaEnd,
      progressionAtRashiStart: progressionAtRashiStart,
      progressionAtRashiEnd: progressionAtRashiEnd,
    );
  }
}

class _ProgressionBounds {
  const _ProgressionBounds({
    required this.progressionAtPadaStart,
    required this.progressionAtPadaEnd,
    required this.progressionAtRashiStart,
    required this.progressionAtRashiEnd,
  });

  final double progressionAtPadaStart;
  final double progressionAtPadaEnd;
  final double progressionAtRashiStart;
  final double progressionAtRashiEnd;
}
