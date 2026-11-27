/// Shared Vimshottari dasha lord order and year durations.
class VimshottariRules {
  const VimshottariRules._();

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

  /// Zero-based index for [lordName].
  static int indexOf(String lordName) {
    final index = lords.indexOf(lordName);
    if (index < 0) {
      throw ArgumentError.value(lordName, 'lordName', 'Unknown dasha lord.');
    }
    return index;
  }

  /// Lord at [offset] steps from [startIndex] in the Vimshottari cycle.
  static String lordAtOffset(int startIndex, int offset) {
    return lords[(startIndex + offset) % lords.length];
  }

  /// Full mahadasha duration for [lordName] in years.
  static double mahadashaYearsFor(String lordName) {
    return lordYears[indexOf(lordName)];
  }

  /// Sub-period duration within a parent dasha of [parentDurationYears].
  static double subPeriodYears({
    required double parentDurationYears,
    required String subLord,
  }) {
    return parentDurationYears * lordYears[indexOf(subLord)] / totalCycleYears;
  }

  /// Antardasha duration within a mahadasha of [mahadashaYears] years.
  static double antardashaYears({
    required double mahadashaYears,
    required String antardashaLord,
  }) {
    return subPeriodYears(
      parentDurationYears: mahadashaYears,
      subLord: antardashaLord,
    );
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

