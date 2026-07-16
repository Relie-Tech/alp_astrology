import 'package:sweph/sweph.dart';

import 'alp_boundary_constants.dart';

/// Frozen timezone and ayanamsa settings for [AlpBoundaryEngine].
///
/// All ephemeris math runs on UTC; civil IST is used for input interpretation
/// and output display only.
class AlpBoundaryConfig {
  /// Creates frozen ALP boundary configuration.
  const AlpBoundaryConfig();

  /// Default frozen IST + Lahiri settings.
  static const defaults = AlpBoundaryConfig();

  /// IANA timezone for civil wall-clock (always IST).
  String get timezoneId => AlpBoundaryConstants.displayTimezoneId;

  /// UTC offset in hours (always IST +5:30).
  double get timezoneOffsetHours =>
      AlpBoundaryConstants.displayTimezoneOffsetHours;

  /// Resolved UTC offset used for Julian day conversion.
  double get resolvedTimezoneOffsetHours => timezoneOffsetHours;

  /// Frozen Lahiri ayanamsa matching the legacy application.
  SiderealMode get siderealMode => AlpBoundaryConstants.ayanamsaMode;
}
