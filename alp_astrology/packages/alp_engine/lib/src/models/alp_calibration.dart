/// Sidereal longitude calibration applied after Swiss Ephemeris ayanamsa.
///
/// Offsets are expressed in arcseconds and subtracted from ephemeris
/// sidereal longitudes so charts can be aligned with inventor / legacy tables
/// without hardcoding individual chart longitudes.
class AlpSiderealCalibration {
  /// Creates [AlpSiderealCalibration].
  const AlpSiderealCalibration({
    this.offsetArcseconds = 0,
  });

  /// Arcseconds subtracted from ephemeris sidereal longitudes.
  ///
  /// Positive values rotate the chart slightly earlier in the zodiac
  /// (legacy ALP tables typically sit ~1″ behind raw SE Lahiri ascendants).
  final double offsetArcseconds;

  /// Default parity frame for inventor ALP tables with Lahiri ayanamsa.
  static const AlpSiderealCalibration inventorLahiriParity =
      AlpSiderealCalibration(offsetArcseconds: 1);

  /// Applies [offsetArcseconds] to [siderealLongitude] (degrees, 0–360).
  double apply(double siderealLongitude) {
    if (offsetArcseconds == 0) {
      return siderealLongitude;
    }
    var adjusted = siderealLongitude - (offsetArcseconds / 3600);
    adjusted %= 360;
    if (adjusted < 0) {
      adjusted += 360;
    }
    return adjusted;
  }
}

/// Vikalai progression rate constants for ALP calendar-age arc.
///
/// Inventor rule: 3° per calendar year = 10 800 vikalai/year, 30 vikalai/day,
/// 1.25 vikalai/hour. Legacy corrects clock↔vikalai mapping with the tropical
/// year length embedded in the 120-year / 360° zodiac cycle.
class AlpProgressionCalibration {
  /// Creates [AlpProgressionCalibration].
  const AlpProgressionCalibration({
    this.baseSecondsPerVikalai = 2880,
    this.tropicalYearDays = 365.2462,
    this.meanGregorianYearDays = 365 + 97 / 400,
    this.zodiacCycleYears = 120,
    this.vikalaiPerYear = 10800,
    this.vikalaiPerMonth = 900,
    this.vikalaiPerDay = 30,
    this.vikalaiPerDegree = 3600,
  });

  /// Inventor base: one vikalai equals this many calendar seconds.
  final double baseSecondsPerVikalai;

  /// Tropical year in the ALP 120-year zodiac cycle (360° ÷ 3°/y).
  final double tropicalYearDays;

  /// Mean Gregorian year (365 + 97/400 days).
  final double meanGregorianYearDays;

  /// Full zodiac cycle in years.
  final int zodiacCycleYears;

  /// Vikalai per calendar year/month/day (structural buckets).
  final int vikalaiPerYear;
  final int vikalaiPerMonth;
  final int vikalaiPerDay;

  /// Vikalai per degree of sidereal arc.
  final double vikalaiPerDegree;

  /// Default legacy/inventor calibration.
  static const AlpProgressionCalibration legacy = AlpProgressionCalibration();

  /// Calendar seconds per vikalai for clock↔vikalai conversion.
  ///
  /// Derived from the tropical zodiac rate: 360° in [zodiacCycleYears]
  /// tropical years → one vikalai spans
  /// [baseSecondsPerVikalai] × [tropicalYearDays] / 360 calendar seconds.
  double get secondsPerVikalai =>
      baseSecondsPerVikalai * tropicalYearDays / 360;

  /// Extra vikalai accrued per elapsed calendar year over a full zodiac cycle.
  ///
  /// Legacy tables distribute one vikalai of arc (~1″) across [zodiacCycleYears].
  double vikalaiCycleCorrectionForAge({
    required int years,
    required int months,
    required int days,
  }) {
    final elapsedYears = years + (months / 12) + (days / meanGregorianYearDays);
    if (elapsedYears <= 0) {
      return 0;
    }
    return elapsedYears / zodiacCycleYears;
  }
}
