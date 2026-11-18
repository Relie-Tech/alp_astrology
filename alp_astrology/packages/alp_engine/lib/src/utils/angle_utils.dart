/// Sidereal angle normalization and DMS decomposition utilities.
abstract final class AngleUtils {
  /// Computes the forward circular arc from [fromLongitude] to [toLongitude] in [0°, 360°).
  static double forwardArcDegrees({
    required double fromLongitude,
    required double toLongitude,
  }) {
    return normalizeLongitude(toLongitude - fromLongitude);
  }

  /// Normalizes [longitude] into the half-open interval [0°, 360°).
  static double normalizeLongitude(double longitude) {
    var normalized = longitude % 360.0;
    if (normalized < 0) {
      normalized += 360.0;
    }
    return normalized;
  }

  /// Decomposes [longitude] into whole-degree, kalai, and vikalai within the sign.
  static SignArc decomposeWithinSign(double longitude) {
    final normalized = normalizeLongitude(longitude);
    final signIndex = (normalized / RasiArc.spanDegrees).floor() % RasiArc.count;
    final inSign = normalized - signIndex * RasiArc.spanDegrees;

    var degrees = inSign.floor();
    var remainder = inSign - degrees;

    var kalai = (remainder * 60).floor();
    remainder -= kalai / 60.0;

    var vikalai = (remainder * 3600).roundToDouble();

    if (vikalai == 60) {
      vikalai = 0;
      kalai += 1;
    }
    if (kalai == 60) {
      kalai = 0;
      degrees += 1;
    }

    return SignArc(
      degrees: degrees,
      kalai: kalai,
      vikalai: vikalai,
      longitudeInsideSign: inSign,
    );
  }
}

/// Rasi span constants for angle math.
abstract final class RasiArc {
  static const double spanDegrees = 30;
  static const int count = 12;
}

/// Kalai / vikalai components within a rasi.
class SignArc {
  /// Creates [SignArc].
  const SignArc({
    required this.degrees,
    required this.kalai,
    required this.vikalai,
    required this.longitudeInsideSign,
  });

  /// Whole degrees within the rasi (0–29).
  final int degrees;

  /// Kalai (arc-minutes) within the current degree.
  final int kalai;

  /// Vikalai (arc-seconds) within the current kalai.
  final double vikalai;

  /// Decimal degree offset inside the rasi (0 ≤ value < 30).
  final double longitudeInsideSign;
}
