/// Tamil solar month names in sign order (Mesha → Meena).
abstract final class TamilSolarCalendar {
  static const List<String> monthNames = <String>[
    'Chithirai',
    'Vaikasi',
    'Aani',
    'Aadi',
    'Aavani',
    'Purattasi',
    'Aippasi',
    'Karthigai',
    'Margazhi',
    'Thai',
    'Masi',
    'Panguni',
  ];

  /// Tamil solar month from sidereal Sun longitude.
  static String monthFromSunLongitude(double sunLongitude) {
    final index = (sunLongitude / 30).floor() % 12;
    return monthNames[index];
  }

  /// Day number within the current Tamil solar month at [sunrise].
  ///
  /// Day 1 is the calendar date on which solar ingress (sankranti) occurs,
  /// matching standard Tamil panchangam / ALP convention.
  static int dayNumber({
    required DateTime sankranti,
    required DateTime sunrise,
  }) {
    final dayOne = DateTime(sankranti.year, sankranti.month, sankranti.day);
    final currentDay = DateTime(sunrise.year, sunrise.month, sunrise.day);
    final day = currentDay.difference(dayOne).inDays + 1;
    return day < 1 ? 1 : day;
  }

  /// @deprecated Use [TamilSolarMonthService] with Swiss Ephemeris sankranti.
  @Deprecated('Use TamilSolarMonthService.resolve instead of degree approximation.')
  static int approximateDayFromSunLongitude(double sunLongitude) {
    var offset = sunLongitude % 30;
    if (offset < 0) {
      offset += 30;
    }
    return offset.floor().clamp(0, 29) + 1;
  }
}
