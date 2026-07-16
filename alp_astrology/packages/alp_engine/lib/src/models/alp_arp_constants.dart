/// Vimshottari-scaled ARP progression constants.
///
/// ARP (Akshaya Rasi Point) uses birth Moon as anchor and applies the same
/// inventor calendar-age arc as ALP, scaled by the 120-year Vimshottari cycle
/// over [progressionDenominatorYears] (validated Thiruvarur golden, Jul 2026).
abstract final class AlpArpConstants {
  /// Full Vimshottari mahadasha cycle (years).
  static const double vimshottariCycleYears = 120;

  /// Inventor denominator for ARP arc scale (calendar-age progression).
  static const double progressionDenominatorYears = 313;

  /// Multiplier applied to [AlpProgressionService] degrees for ARP arc.
  static const double progressionScale =
      vimshottariCycleYears / progressionDenominatorYears;
}
