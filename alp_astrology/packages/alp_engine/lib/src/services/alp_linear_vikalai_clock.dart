import '../models/alp_calibration.dart';
import '../utils/alp_timezone_handler.dart';

/// Linear inventor vikalai clock — constant seconds per arc-second of progression.
///
/// Maps cumulative progression degrees to elapsed calendar seconds via:
/// `elapsedSeconds = round(progressionDegrees × vikalaiPerDegree × secondsPerVikalai)`
///
/// At default calibration this yields **2922 s (48m 42s)** per 1″ of progression,
/// matching legacy ALP tables. No calendar year/month/day bucket inversion.
abstract final class AlpLinearVikalaiClock {
  /// Default inventor calibration (365.25-day solar year → 2922 s/vikalai).
  static const AlpProgressionCalibration defaultCalibration =
      AlpProgressionCalibration.legacy;

  /// Calendar seconds per 1″ of sidereal progression (1 vikalai).
  static double secondsPerArcsecond({
    AlpProgressionCalibration calibration = defaultCalibration,
  }) {
    return calibration.secondsPerVikalai;
  }

  /// Elapsed calendar seconds from birth for [progressionDegrees].
  static int elapsedSecondsForProgression({
    required double progressionDegrees,
    AlpProgressionCalibration calibration = defaultCalibration,
  }) {
    final totalVikalai = progressionDegrees * calibration.vikalaiPerDegree;
    return (totalVikalai * calibration.secondsPerVikalai).round();
  }

  /// Civil instant when cumulative progression from [birthDateTime] equals
  /// [progressionDegrees], using the linear vikalai clock only.
  static DateTime momentAtProgressionDegrees({
    required DateTime birthDateTime,
    required double progressionDegrees,
    AlpProgressionCalibration calibration = defaultCalibration,
  }) {
    final elapsedSeconds = elapsedSecondsForProgression(
      progressionDegrees: progressionDegrees,
      calibration: calibration,
    );
    return AlpTimezoneHandler.localFromBirthUtcAnchor(
      birthLocal: birthDateTime,
      elapsedSecondsFromBirth: elapsedSeconds,
    );
  }
}
