/// Tamil solar month names and day-one rules (Mesha → Meena).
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

  /// 60-year Tamil cycle; index 0 = Prabhava in Gregorian 1987 (from Chithirai).
  static const List<String> yearNames = <String>[
    'Prabhava',
    'Vibhava',
    'Shukla',
    'Pramoduta',
    'Prajapati',
    'Angirasa',
    'Shrimukha',
    'Bhava',
    'Yuva',
    'Dhatri',
    'Ishvara',
    'Bahudhanya',
    'Pramadi',
    'Vikrama',
    'Vrisha',
    'Chitrabhanu',
    'Svabhanu',
    'Tarana',
    'Parthiva',
    'Vyaya',
    'Sarvajit',
    'Sarvadhari',
    'Virodhi',
    'Vikrita',
    'Khara',
    'Nandana',
    'Vijaya',
    'Jaya',
    'Manmatha',
    'Durmukhi',
    'Hevilambi',
    'Vilambi',
    'Vikari',
    'Sharvari',
    'Plava',
    'Shubhakrut',
    'Shobhakrut',
    'Krodhi',
    'Visvavasu',
    'Parabhava',
    'Plavanga',
    'Kilaka',
    'Saumya',
    'Sadharana',
    'Virodhikrut',
    'Paridhavi',
    'Pramadicha',
    'Ananda',
    'Rakshasa',
    'Nala',
    'Pingala',
    'Kalayukti',
    'Siddharthi',
    'Raudra',
    'Durmati',
    'Dundubhi',
    'Rudhirodgari',
    'Raktakshi',
    'Krodhana',
    'Akshaya',
  ];

  /// One ghatika = 24 minutes. Day-one uses 13 ghatikas after sunrise.
  static const int ghatikaMinutes = 24;
  static const int dayOneGhatikaCount = 13;
  static const int dayOneLimitMinutes = ghatikaMinutes * dayOneGhatikaCount;

  /// Tamil solar month from sidereal Sun longitude.
  static String monthFromSunLongitude(double sunLongitude) {
    final index = (sunLongitude / 30).floor() % 12;
    return monthNames[index];
  }

  /// Calendar date of Tamil month day 1 using the traditional 13-ghatika rule.
  ///
  /// If sankranti occurs at or before sunrise + 13 ghatikas (5h 12m) on that
  /// civil day, that date is day 1; otherwise day 1 is the next civil date.
  static DateTime dayOneDate({
    required DateTime sankranti,
    required DateTime sunriseOnSankrantiDay,
  }) {
    final limit = sunriseOnSankrantiDay.add(
      const Duration(minutes: dayOneLimitMinutes),
    );
    final sankrantiDay = DateTime(
      sankranti.year,
      sankranti.month,
      sankranti.day,
    );
    if (!sankranti.isAfter(limit)) {
      return sankrantiDay;
    }
    return sankrantiDay.add(const Duration(days: 1));
  }

  /// Day number within the Tamil solar month for [sunrise]'s calendar date.
  static int dayNumber({
    required DateTime dayOne,
    required DateTime sunrise,
  }) {
    final currentDay = DateTime(sunrise.year, sunrise.month, sunrise.day);
    final day = currentDay.difference(dayOne).inDays + 1;
    return day < 1 ? 1 : day;
  }

  /// Tamil year name from the Gregorian year that contains Chithirai day 1.
  ///
  /// [chithiraiYear] is the Gregorian year of that Chithirai (e.g. 2025 for
  /// Visvavasu), not necessarily [calendarDay.year] before New Year.
  static String yearNameForChithiraiYear(int chithiraiYear) {
    final index = (chithiraiYear - 1987 + 60) % 60;
    return yearNames[index];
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
