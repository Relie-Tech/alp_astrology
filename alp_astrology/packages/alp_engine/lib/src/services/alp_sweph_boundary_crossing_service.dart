import '../models/alp_ephemeris_epoch.dart';
import '../utils/angle_utils.dart';
import 'alp_longitude_evaluator.dart';
import 'alp_velocity_calculator.dart';

/// Iterative ephemeris root-finding for exact 3° ALP longitude crossings.
///
/// Searches purely on the Julian Day (UT) axis. Each probe calls
/// [AlpLongitudeEvaluator.longitudeAtJulianDayUt] — no flat day/year offsets.
class AlpSwephBoundaryCrossingService {
  /// Creates [AlpSwephBoundaryCrossingService].
  const AlpSwephBoundaryCrossingService({
    required AlpLongitudeEvaluator longitudeEvaluator,
  }) : _longitudeEvaluator = longitudeEvaluator;

  final AlpLongitudeEvaluator _longitudeEvaluator;

  /// Nominal pada span ceiling in days (3° ≈ 1 solar year; search bracket only).
  static const double nominalPadaDays = 405;

  /// Minimum pada span on the calendar grid (1 year block floor).
  static const double minPadaDays = 360;

  /// Ten-pada rashi epoch ceiling (~10 solar years).
  static const double maxRashiDays =
      nominalPadaDays * AlpRashiConstants.padasPerRashi;

  /// Maximum search horizon in days (~120 padas).
  static const double maxSearchDays = nominalPadaDays * 120;

  /// One second expressed as a Julian day fraction.
  static const double julianSecond = 1.0 / 86400.0;

  /// Longitude match tolerance (≈ 0.036 arcsecond).
  static const double longitudeTolerance = 1e-7;

  /// Last Julian day (UT) when ALP lagna crossed [boundaryLongitude] at or
  /// before [beforeJulianDayUt].
  Future<double> crossingJulianDayAtOrBefore({
    required AlpEphemerisEpoch epoch,
    required double boundaryLongitude,
    required double beforeJulianDayUt,
  }) async {
    final boundary = AngleUtils.normalizeLongitude(boundaryLongitude);
    final lonAtEvent = await _longitudeEvaluator.longitudeAtJulianDayUt(
      julianDayUt: beforeJulianDayUt,
      epoch: epoch,
    );
    final arcInsidePada = AlpVelocityCalculator.forwardArcDegrees(
      fromLongitude: boundary,
      toLongitude: lonAtEvent,
    );

    if (arcInsidePada <= longitudeTolerance) {
      return beforeJulianDayUt;
    }

    var low = beforeJulianDayUt - _nominalDaysForArc(arcInsidePada);
    final expanded = await _expandLowerBoundUntilBeforeBoundary(
      epoch: epoch,
      boundaryLongitude: boundary,
      beforeJulianDayUt: beforeJulianDayUt,
      initialLow: low,
    );
    low = expanded;

    return _findCrossingJulianDay(
      epoch: epoch,
      boundaryLongitude: boundary,
      searchFromJd: low,
      searchToJd: beforeJulianDayUt,
      wantAtOrBefore: true,
    );
  }

  /// First Julian day (UT) when ALP lagna crosses [boundaryLongitude] strictly
  /// after [afterJulianDayUt].
  Future<double> crossingJulianDayAfter({
    required AlpEphemerisEpoch epoch,
    required double boundaryLongitude,
    required double afterJulianDayUt,
  }) async {
    final boundary = AngleUtils.normalizeLongitude(boundaryLongitude);
    final lonAtAnchor = await _longitudeEvaluator.longitudeAtJulianDayUt(
      julianDayUt: afterJulianDayUt,
      epoch: epoch,
    );
    final arcNeeded = AlpVelocityCalculator.forwardArcDegrees(
      fromLongitude: lonAtAnchor,
      toLongitude: boundary,
    );

    if (arcNeeded <= longitudeTolerance) {
      return afterJulianDayUt + julianSecond;
    }

    var high = afterJulianDayUt + _nominalDaysForArc(arcNeeded);
    high = await _expandUpperBoundUntilBoundaryReached(
      epoch: epoch,
      boundaryLongitude: boundary,
      afterJulianDayUt: afterJulianDayUt,
      initialHigh: high,
    );

    return _findCrossingJulianDay(
      epoch: epoch,
      boundaryLongitude: boundary,
      searchFromJd: afterJulianDayUt + julianSecond,
      searchToJd: high,
      wantAtOrBefore: false,
    );
  }

  /// Chain-linked Julian day crossings for ordered [boundaryLongitudes].
  Future<List<double>> chainLinkedCrossingJulianDays({
    required AlpEphemerisEpoch epoch,
    required List<double> boundaryLongitudes,
    required double anchorJulianDayUt,
  }) async {
    if (boundaryLongitudes.isEmpty) {
      return const <double>[];
    }

    final crossings = <double>[];
    for (var index = 0; index < boundaryLongitudes.length; index++) {
      final boundary = AngleUtils.normalizeLongitude(
        boundaryLongitudes[index],
      );

      if (index == 0) {
        crossings.add(
          await crossingJulianDayAtOrBefore(
            epoch: epoch,
            boundaryLongitude: boundary,
            beforeJulianDayUt: anchorJulianDayUt,
          ),
        );
        continue;
      }

      final previous = crossings.last;
      final previousBoundary = AngleUtils.normalizeLongitude(
        boundaryLongitudes[index - 1],
      );

      if ((boundary - previousBoundary).abs() < 1e-9 ||
          (360 - (boundary - previousBoundary).abs()).abs() < 1e-9) {
        crossings.add(previous);
        continue;
      }

      crossings.add(
        await crossingJulianDayAfter(
          epoch: epoch,
          boundaryLongitude: boundary,
          afterJulianDayUt: previous,
        ),
      );
    }

    return crossings;
  }

  Future<double> _findCrossingJulianDay({
    required AlpEphemerisEpoch epoch,
    required double boundaryLongitude,
    required double searchFromJd,
    required double searchToJd,
    required bool wantAtOrBefore,
  }) async {
    if (searchToJd < searchFromJd) {
      throw ArgumentError('searchToJd must not be before searchFromJd.');
    }

    var low = searchFromJd;
    var high = searchToJd;

    while ((high - low) > julianSecond) {
      final mid = (low + high) / 2;
      final offset = await _signedOffsetFromBoundary(
        epoch: epoch,
        boundaryLongitude: boundaryLongitude,
        julianDayUt: mid,
      );

      final isAtOrPastBoundary = offset >= -longitudeTolerance;
      if (wantAtOrBefore) {
        if (isAtOrPastBoundary) {
          high = mid;
        } else {
          low = mid;
        }
      } else {
        if (isAtOrPastBoundary) {
          high = mid;
        } else {
          low = mid;
        }
      }
    }

    return high;
  }

  Future<double> _signedOffsetFromBoundary({
    required AlpEphemerisEpoch epoch,
    required double boundaryLongitude,
    required double julianDayUt,
  }) {
    return alpSignedOffsetFromBoundary(
      evaluator: _longitudeEvaluator,
      epoch: epoch,
      boundaryLongitude: boundaryLongitude,
      julianDayUt: julianDayUt,
    );
  }

  double _nominalDaysForArc(double arcDegrees) {
    final scale = arcDegrees / AlpPadaConstants.spanDegrees;
    final days = nominalPadaDays * scale;
    return days.clamp(minPadaDays, maxSearchDays);
  }

  Future<double> _expandLowerBoundUntilBeforeBoundary({
    required AlpEphemerisEpoch epoch,
    required double boundaryLongitude,
    required double beforeJulianDayUt,
    required double initialLow,
  }) async {
    var cursor = initialLow;
    var guard = 0;

    while (guard < 24) {
      final offset = await _signedOffsetFromBoundary(
        epoch: epoch,
        boundaryLongitude: boundaryLongitude,
        julianDayUt: cursor,
      );
      if (offset < -longitudeTolerance) {
        return cursor;
      }
      cursor -= 30;
      guard++;
    }

    return cursor;
  }

  Future<double> _expandUpperBoundUntilBoundaryReached({
    required AlpEphemerisEpoch epoch,
    required double boundaryLongitude,
    required double afterJulianDayUt,
    required double initialHigh,
  }) async {
    var cursor = initialHigh;
    var guard = 0;

    while (guard < 24) {
      final offset = await _signedOffsetFromBoundary(
        epoch: epoch,
        boundaryLongitude: boundaryLongitude,
        julianDayUt: cursor,
      );
      if (offset >= -longitudeTolerance) {
        return cursor;
      }
      cursor += 30;
      guard++;
    }

    return cursor;
  }
}
