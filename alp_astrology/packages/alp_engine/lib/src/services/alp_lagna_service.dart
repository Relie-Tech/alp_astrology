import '../models/alp_ephemeris_context.dart';
import 'alp_progression_service.dart';
import 'alp_velocity_calculator.dart';

/// Evaluates sidereal ALP lagna longitude at any calendar instant.
///
/// Progression follows inventor calendar-age vikalai (3°/year, 15′/month,
/// 30″/day, 1.25 vikalai/hour). Boundary crossing times are found by
/// binary search on this longitude — never by adding flat day blocks.
class AlpLagnaService {
  /// Creates [AlpLagnaService].
  const AlpLagnaService();

  /// Sidereal ALP lagna longitude at [moment] for [context].
  double longitudeAt({
    required AlpEphemerisContext context,
    required DateTime moment,
  }) {
    return AlpProgressionService.alpLongitudeAt(
      birthLagnaLongitude: context.birthLagnaLongitude,
      birthDateTime: context.birthDateTime,
      moment: moment,
    );
  }

  /// Signed ALP progression degrees between [birthDateTime] and [moment].
  double progressionDegreesBetween({
    required DateTime birthDateTime,
    required DateTime moment,
  }) {
    return AlpProgressionService.progressionDegreesBetween(
      birthDateTime: birthDateTime,
      moment: moment,
    );
  }

  /// Forward arc in degrees from [boundaryLongitude] to ALP lagna at [moment].
  double forwardArcFromBoundary({
    required AlpEphemerisContext context,
    required double boundaryLongitude,
    required DateTime moment,
  }) {
    final lon = longitudeAt(context: context, moment: moment);
    return AlpVelocityCalculator.forwardArcDegrees(
      fromLongitude: boundaryLongitude,
      toLongitude: lon,
    );
  }
}
