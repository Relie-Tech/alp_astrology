import '../models/alp_duration_breakdown.dart';
import '../utils/angle_utils.dart';
import '../utils/nakshatra_resolver.dart';
import 'age_calculation_service.dart';

/// Nakshatra pada geometry (108 padas × 3°20′ = 360°).
abstract final class AlpPadaConstants {
  /// Sidereal arc of one nakshatra pada (360° ÷ 108 = 3°20′).
  static const double spanDegrees = 360 / 108;

  static const int arcminutesPerPada = 200;
  static const int arcsecondsPerPada = 12000;
  static const int padasPerCircle = 108;
  static const int padasPerNakshatra = 4;
}

/// Sidereal rashi geometry (9 × 3°20′ = 30°).
abstract final class AlpRashiConstants {
  static const double spanDegrees = 30;
  static const int padasPerRashi = 9;
}

/// Forward arc and duration helpers shared by ALP boundary services.
abstract final class AlpVelocityCalculator {
  static const AgeCalculationService _ageService = AgeCalculationService();

  /// Forward arc from [fromLongitude] to [toLongitude] on the zodiac circle.
  static double forwardArcDegrees({
    required double fromLongitude,
    required double toLongitude,
  }) {
    var arc = AngleUtils.normalizeLongitude(toLongitude) -
        AngleUtils.normalizeLongitude(fromLongitude);
    if (arc < 0) {
      arc += 360;
    }
    return arc;
  }

  /// Forward arc expressed in arcminutes.
  static double forwardArcminutes({
    required double fromLongitude,
    required double toLongitude,
  }) {
    return forwardArcDegrees(
      fromLongitude: fromLongitude,
      toLongitude: toLongitude,
    ) * 60;
  }

  /// Elapsed block between two absolute ephemeris instants.
  static AlpDurationBreakdown durationBetween({
    required DateTime from,
    required DateTime to,
  }) {
    if (to.isBefore(from)) {
      throw ArgumentError('to must not be before from.');
    }
    if (to.isAtSameMomentAs(from)) {
      return const AlpDurationBreakdown(
        days: 0,
        hours: 0,
        minutes: 0,
        seconds: 0,
      );
    }

    final age = _ageService.calculate(
      birthDateTime: from,
      currentDateTime: to,
    );
    return AlpDurationBreakdown(
      days: age.days,
      hours: age.hours,
      minutes: age.minutes,
      seconds: age.seconds,
    );
  }
}

/// Zero-based global pada index (0–107) from sidereal [longitude].
int alpGlobalPadaIndex(double longitude) {
  final nakshatra = NakshatraResolver.resolve(longitude);
  return nakshatra.index * AlpPadaConstants.padasPerNakshatra +
      (nakshatra.pada - 1);
}

/// Longitude at pada start for [globalPadaIndex] on the 108-pada grid.
double alpPadaStartLongitude(int globalPadaIndex) {
  final nakshatraIndex = globalPadaIndex ~/ AlpPadaConstants.padasPerNakshatra;
  final pada = (globalPadaIndex % AlpPadaConstants.padasPerNakshatra) + 1;
  return NakshatraResolver.padaStartLongitude(
    nakshatraIndex: nakshatraIndex,
    pada: pada,
  );
}

/// Longitude at pada end for [globalPadaIndex] on the 108-pada grid.
double alpPadaEndLongitude(int globalPadaIndex) {
  final nakshatraIndex = globalPadaIndex ~/ AlpPadaConstants.padasPerNakshatra;
  final pada = (globalPadaIndex % AlpPadaConstants.padasPerNakshatra) + 1;
  return NakshatraResolver.padaEndLongitude(
    nakshatraIndex: nakshatraIndex,
    pada: pada,
  );
}
