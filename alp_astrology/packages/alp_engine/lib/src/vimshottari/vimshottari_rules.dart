/// Shared Vimshottari dasha lord order and year durations.
abstract final class VimshottariRules {
  static const List<String> lords = <String>[
    'Ketu',
    'Venus',
    'Sun',
    'Moon',
    'Mars',
    'Rahu',
    'Jupiter',
    'Saturn',
    'Mercury',
  ];

  static const List<double> lordYears = <double>[
    7,
    20,
    6,
    10,
    7,
    18,
    16,
    19,
    17,
  ];

  static const double totalCycleYears = 120;

  /// Default Solar year duration in days (legacy ALP baseline: 365.2462 days/year).
  static const double daysPerYear = 365.2462;

  /// Exact Solar Tropical year duration (365.24219 days/year) matching Ayya's golden baseline.
  static const double solarTropicalYearDays = 365.24219;

  /// Savana Vedic year duration (360 days/year).
  static const double savanaYearDays = 360.0;

  static int indexOf(String lordName) {
    final index = lords.indexOf(lordName);
    if (index < 0) {
      throw ArgumentError.value(lordName, 'lordName', 'Unknown dasha lord.');
    }
    return index;
  }

  static String lordAtOffset(int startIndex, int offset) {
    return lords[(startIndex + offset) % lords.length];
  }

  static double subPeriodYears({
    required double parentDurationYears,
    required String subLord,
  }) {
    return parentDurationYears * lordYears[indexOf(subLord)] / totalCycleYears;
  }

  /// Adds fractional [years] to [start] using [daysPerYear].
  static DateTime addYears(
    DateTime start,
    double years, {
    double daysPerYear = VimshottariRules.daysPerYear,
  }) {
    if (years <= 0) {
      return start;
    }
    final microsPerYear = daysPerYear * Duration.microsecondsPerDay;
    final micros = (years * microsPerYear).round();
    return start.add(Duration(microseconds: micros));
  }
}

