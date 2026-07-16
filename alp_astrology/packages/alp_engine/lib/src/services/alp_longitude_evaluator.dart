import '../models/alp_ephemeris_epoch.dart';
import '../utils/angle_utils.dart';
import '../utils/julian_day_converter.dart';
import 'alp_progression_service.dart';
import 'alp_sweph_boundary_crossing_service.dart';
import 'alp_velocity_calculator.dart';

/// Evaluates sidereal ALP lagna longitude at an absolute Julian day (UT).
abstract interface class AlpLongitudeEvaluator {
  /// ALP lagna in degrees at [julianDayUt] relative to [epoch].
  Future<double> longitudeAtJulianDayUt({
    required double julianDayUt,
    required AlpEphemerisEpoch epoch,
  });
}

/// ALP calendar-age progression (3° per solar year, 30° per 10-year rashi).
///
/// Longitude at each JD probe is derived from inventor vikalai progression
/// anchored at [AlpEphemerisEpoch.epochLocalDateTime] — not from variable
/// astronomical transit speeds or flat day-block offsets.
final class CalendarAlpLongitudeEvaluator implements AlpLongitudeEvaluator {
  /// Creates [CalendarAlpLongitudeEvaluator].
  const CalendarAlpLongitudeEvaluator();

  @override
  Future<double> longitudeAtJulianDayUt({
    required double julianDayUt,
    required AlpEphemerisEpoch epoch,
  }) async {
    final anchor = epoch.epochLocalDateTime;
    if (anchor == null) {
      throw StateError(
        'AlpEphemerisEpoch.epochLocalDateTime is required for ALP progression.',
      );
    }

    if ((julianDayUt - epoch.epochJulianDayUt).abs() <=
        1.0 / JulianDayConverter.secondsPerDay) {
      return AngleUtils.normalizeLongitude(epoch.epochAlpLagnaLongitude);
    }

    final moment = JulianDayConverter.localFromJulianDayUt(
      julianDayUt: julianDayUt,
      timezoneOffsetHours: epoch.timezoneOffsetHours,
    );

    final progression = AlpProgressionService.progressionDegreesBetween(
      birthDateTime: anchor,
      moment: moment,
    );

    return AngleUtils.normalizeLongitude(
      epoch.epochAlpLagnaLongitude + progression,
    );
  }
}

/// Test alias — calendar progression without native Sweph at probe time.
typedef JulianAlpLongitudeEvaluator = CalendarAlpLongitudeEvaluator;

/// Production alias — epoch lagna from Sweph; probes use calendar progression.
typedef SwephAlpLongitudeEvaluator = CalendarAlpLongitudeEvaluator;

/// Signed offset of ALP lagna from a boundary at [julianDayUt].
Future<double> alpSignedOffsetFromBoundary({
  required AlpLongitudeEvaluator evaluator,
  required AlpEphemerisEpoch epoch,
  required double boundaryLongitude,
  required double julianDayUt,
}) async {
  final lon = await evaluator.longitudeAtJulianDayUt(
    julianDayUt: julianDayUt,
    epoch: epoch,
  );
  var delta = AngleUtils.normalizeLongitude(lon) -
      AngleUtils.normalizeLongitude(boundaryLongitude);
  if (delta > 180) {
    delta -= 360;
  } else if (delta < -180) {
    delta += 360;
  }
  return delta;
}

/// Julian day (UT) for local civil [moment] via [JulianDayConverter].
double julianDayUtForLocal({
  required DateTime localMoment,
  required double timezoneOffsetHours,
}) {
  return JulianDayConverter.julianDayUtFromLocal(
    localMoment: localMoment,
    timezoneOffsetHours: timezoneOffsetHours,
  );
}

/// Local civil time from Julian day (UT).
DateTime localFromJulianDayUt({
  required double julianDayUt,
  required double timezoneOffsetHours,
}) {
  return JulianDayConverter.localFromJulianDayUt(
    julianDayUt: julianDayUt,
    timezoneOffsetHours: timezoneOffsetHours,
  );
}

/// ALP progression invariants (3°/year, 9 padas per rashi, ~405-day pada).
abstract final class AlpProgressionConstants {
  /// Sidereal arc advanced per calendar year block.
  static const double degreesPerYear = 3;

  /// Calendar years spanned by one full rashi (9 × 3°20′ at 3°/year).
  static const int yearsPerRashi = 10;

  /// Degrees per pada slot.
  static const double degreesPerPada = AlpPadaConstants.spanDegrees;

  /// Nominal pada span ceiling used for JD search brackets (days).
  static const double maxPadaDays =
      AlpSwephBoundaryCrossingService.nominalPadaDays;

  /// Minimum expected pada span on the calendar grid (days).
  static const double minPadaDays = 360;

  /// Nominal rashi epoch span (9 padas × 405 days reference).
  static const double maxRashiDays = maxPadaDays * AlpRashiConstants.padasPerRashi;
}
