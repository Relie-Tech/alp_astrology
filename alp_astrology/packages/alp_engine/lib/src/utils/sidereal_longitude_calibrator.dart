import '../models/alp_calibration.dart';

/// Applies [AlpSiderealCalibration] to ephemeris sidereal longitudes.
abstract final class SiderealLongitudeCalibrator {
  static double apply(
    double siderealLongitude, {
    AlpSiderealCalibration calibration =
        AlpSiderealCalibration.inventorLahiriParity,
  }) {
    return calibration.apply(siderealLongitude);
  }
}
