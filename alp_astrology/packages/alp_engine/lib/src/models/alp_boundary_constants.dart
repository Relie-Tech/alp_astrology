import 'package:sweph/sweph.dart';

/// Frozen reference constants for legacy ALP boundary parity.
///
/// Birth lagna is computed once (Lahiri + birth UTC instant) and never adjusted
/// during progression or boundary loops.
abstract final class AlpBoundaryConstants {
  /// Legacy app ayanamsa — Lahiri (Chitrapaksha).
  static const SiderealMode ayanamsaMode = SiderealMode.SE_SIDM_LAHIRI;

  /// Civil input/output timezone (IST).
  static const String displayTimezoneId = 'Asia/Kolkata';

  /// IST offset from UTC (+5:30).
  static const double displayTimezoneOffsetHours = 5.5;
}
