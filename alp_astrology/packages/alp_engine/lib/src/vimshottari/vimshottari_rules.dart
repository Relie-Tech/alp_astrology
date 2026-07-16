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
  static const double daysPerYear = 365.25;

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

  static DateTime addYears(DateTime start, double years) {
    if (years <= 0) {
      return start;
    }
    final microsPerYear = daysPerYear * Duration.microsecondsPerDay;
    final micros = (years * microsPerYear).round();
    return start.add(Duration(microseconds: micros));
  }
}
