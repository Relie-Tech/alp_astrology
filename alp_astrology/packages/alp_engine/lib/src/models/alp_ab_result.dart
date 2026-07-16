/// Active AB (Antar Bhukti) slot within the 405-day / 12-rasi wheel.
class AlpAbResult {
  /// Creates [AlpAbResult].
  const AlpAbResult({
    required this.cycleStartTime,
    required this.cycleEndTime,
    required this.slotStartTime,
    required this.slotEndTime,
    required this.slotIndex,
    required this.anchorRashiIndex,
    required this.activeRashiIndex,
    required this.abLongitude,
  });

  /// Start of the parent 405-day AB wheel (ALP nakshatra pada epoch).
  final DateTime cycleStartTime;

  /// End of the parent 405-day AB wheel.
  final DateTime cycleEndTime;

  /// Start of the active 33.75-day rasi slot.
  final DateTime slotStartTime;

  /// End of the active 33.75-day rasi slot.
  final DateTime slotEndTime;

  /// Zero-based slot index within the 12-rasi wheel (0–11).
  final int slotIndex;

  /// ALP rashi index at [cycleStartTime] — slot 0 rashi.
  final int anchorRashiIndex;

  /// Active AB rashi index for [slotIndex].
  final int activeRashiIndex;

  /// Sidereal AB longitude in degrees ([0°, 360°)).
  final double abLongitude;
}

/// Frozen AB timing constants (405 ÷ 12 = 33.75 days per rasi slot).
abstract final class AlpAbConstants {
  /// Rasi slots in one AB wheel.
  static const int slotsPerCycle = 12;

  /// Calendar days per AB rasi slot.
  static const double slotDays = 33.75;

  /// Full AB wheel duration in calendar days.
  static const double cycleDays = 405;

  /// Sidereal arc swept per AB rasi slot.
  static const double degreesPerSlot = 30;

  /// Seconds per AB rasi slot.
  static const double slotDurationSeconds = slotDays * 86400;

  /// Seconds in the full AB wheel.
  static const double cycleDurationSeconds = cycleDays * 86400;
}
