/// Labelled Panchangam value with optional secondary line (end time / note).
class PanchangamValue {
  const PanchangamValue({
    required this.primary,
    this.secondary,
    this.startAt,
    this.endAt,
  });

  final String primary;
  final String? secondary;
  final DateTime? startAt;
  final DateTime? endAt;
}

/// Local time range for inauspicious / muhurta windows.
class PanchangamTimeRange {
  const PanchangamTimeRange({
    required this.start,
    required this.end,
  });

  final DateTime start;
  final DateTime end;
}

/// Full Panchangam payload for one calendar day.
class PanchangamDayResult {
  const PanchangamDayResult({
    required this.weekday,
    required this.nakshatra,
    required this.tithi,
    required this.yoga,
    required this.karana,
    required this.panchaPakshiBird,
    required this.panchaPakshiActivity,
    required this.nakshatraSyllables,
    required this.tamilMonth,
    required this.rahuKalam,
    required this.yamagandam,
    required this.gulikai,
    required this.brahmaMuhurta,
    required this.nakshatraLord,
    required this.tithiLord,
    required this.horaLord,
    required this.sunrise,
    required this.sunset,
    required this.ayanamsaDegrees,
    required this.ritu,
    required this.tamilYear,
    required this.solarMonth,
    required this.lunarMonth,
    required this.isShuklaPaksha,
  });

  final PanchangamValue weekday;
  final PanchangamValue nakshatra;
  final PanchangamValue tithi;
  final PanchangamValue yoga;
  final PanchangamValue karana;
  final PanchangamValue panchaPakshiBird;
  final PanchangamValue panchaPakshiActivity;
  final PanchangamValue nakshatraSyllables;
  final PanchangamValue tamilMonth;
  final PanchangamTimeRange rahuKalam;
  final PanchangamTimeRange yamagandam;
  final PanchangamTimeRange gulikai;
  final PanchangamTimeRange brahmaMuhurta;
  final PanchangamValue nakshatraLord;
  final PanchangamValue tithiLord;
  final PanchangamValue horaLord;
  final DateTime sunrise;
  final DateTime sunset;
  final double ayanamsaDegrees;
  final PanchangamValue ritu;
  final PanchangamValue tamilYear;
  final PanchangamValue solarMonth;
  final PanchangamValue lunarMonth;
  final bool isShuklaPaksha;
}
