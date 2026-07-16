import 'package:sweph/sweph.dart';

/// Supported sidereal ayanamsa modes for ALP boundary calculations.
enum AyanamsaType {
  /// Lahiri (Chitrapaksha) — legacy ALP application reference.
  lahiri,
}

/// Maps [AyanamsaType] to Swiss Ephemeris sidereal modes.
extension AyanamsaTypeSweph on AyanamsaType {
  /// Swiss Ephemeris sidereal mode for this ayanamsa.
  SiderealMode get siderealMode => switch (this) {
        AyanamsaType.lahiri => SiderealMode.SE_SIDM_LAHIRI,
      };
}
