/// Helpers for Vimshottari dasha duration display.
class DashaDuration {
  const DashaDuration._();

  static const double daysPerYear = 365.25;
  static const double solarYearDays = 365.24219;
  static const double savanaYearDays = 360.0;

  /// Splits [totalDays] into years, months, and days components.
  static ({int years, int months, int days}) decomposeDays(int totalDays) {
    if (totalDays < 0) {
      return (years: 0, months: 0, days: 0);
    }

    final yearsPart = totalDays ~/ 365;
    final remainder = totalDays % 365;
    final monthsPart = remainder ~/ 30;
    final daysPart = remainder % 30;
    return (years: yearsPart, months: monthsPart, days: daysPart);
  }

  /// Splits fractional [years] into years, months, and days components using [daysPerYear].
  static ({int years, int months, int days}) decomposeYears(
    double years, {
    double daysPerYear = daysPerYear,
  }) {
    return decomposeDays((years * daysPerYear).round());
  }
}

