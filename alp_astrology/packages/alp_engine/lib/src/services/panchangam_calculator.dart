import '../models/pancha_pakshi_activity.dart';
import '../models/pancha_pakshi_result.dart';
import '../models/panchangam_day_result.dart';
import '../models/rise_set_times.dart';
import '../utils/panchanga_constants.dart';
import '../utils/tamil_solar_calendar.dart';

/// Core Panchanga elements and inauspicious timings for a day.
class PanchangamCalculator {
  const PanchangamCalculator();

  static const double _nakshatraSpan = 360 / 27;
  static const double _tithiSpan = 12;
  static const double _yogaSpan = 360 / 27;
  static const double _karanaSpan = 6;

  PanchangamDayResult build({
    required DateTime date,
    required RiseSetTimes riseSet,
    required double sunLongitude,
    required double moonLongitude,
    required double ayanamsaDegrees,
    required PanchaPakshiResult panchaPakshi,
    required String horaLord,
    int? tamilSolarDay,
    String? tamilSolarMonth,
    DateTime? nakshatraStart,
    DateTime? nakshatraEnd,
    DateTime? tithiEnd,
    DateTime? yogaEnd,
    DateTime? karanaEnd,
  }) {
    final day = DateTime(date.year, date.month, date.day);
    final elongation = _normalize(moonLongitude - sunLongitude);
    final isShukla = elongation < 180;

    final nakshatra = _nakshatraFromMoon(moonLongitude);
    final tithi = _tithiFromElongation(elongation);
    final yoga = _yogaFromLongitudes(sunLongitude, moonLongitude);
    final karana = _karanaFromElongation(elongation);

    final dayYama = panchaPakshi.rows.firstWhere((row) => row.isDay);
    final birdIndex = dayYama.activities
        .indexWhere((activity) => activity == PanchaPakshiActivity.die);
    final resolvedBirdIndex = birdIndex >= 0 ? birdIndex : 0;
    final pakshiBird = PanchaPakshiBird.values[resolvedBirdIndex];
    final pakshiActivity = dayYama.activities[resolvedBirdIndex];

    final rahu = _segmentRange(riseSet, day.weekday, PanchangaConstants.rahuKalamPart);
    final yama = _segmentRange(riseSet, day.weekday, PanchangaConstants.yamagandamPart);
    final gulikai = _segmentRange(riseSet, day.weekday, PanchangaConstants.gulikaiPart);
    final brahma = _brahmaMuhurta(riseSet.sunrise);

    return PanchangamDayResult(
      weekday: _weekdayValue(day),
      nakshatra: PanchangamValue(
        primary: nakshatra.name,
        startAt: nakshatraStart,
        endAt: nakshatraEnd,
        secondary: _formatEnd(nakshatraEnd),
      ),
      tithi: PanchangamValue(
        primary: _tithiLabel(tithi, isShukla),
        secondary: _formatEnd(tithiEnd),
      ),
      yoga: PanchangamValue(
        primary: yoga,
        secondary: _formatEnd(yogaEnd),
      ),
      karana: PanchangamValue(
        primary: karana,
        secondary: _formatEnd(karanaEnd),
      ),
      panchaPakshiBird: PanchangamValue(primary: pakshiBird.name),
      panchaPakshiActivity: PanchangamValue(primary: pakshiActivity.name),
      nakshatraSyllables: PanchangamValue(
        primary: _syllablesForNakshatra(nakshatra.name),
      ),
      tamilMonth: PanchangamValue(
        primary: tamilSolarMonth ??
            TamilSolarCalendar.monthFromSunLongitude(sunLongitude),
        secondary: tamilSolarDay?.toString(),
      ),
      rahuKalam: rahu,
      yamagandam: yama,
      gulikai: gulikai,
      brahmaMuhurta: brahma,
      nakshatraLord: PanchangamValue(
        primary: PanchangaConstants.nakshatraLord[nakshatra.name] ?? '—',
      ),
      tithiLord: PanchangamValue(
        primary: PanchangaConstants.tithiLord[tithi] ?? '—',
      ),
      horaLord: PanchangamValue(primary: horaLord),
      sunrise: riseSet.sunrise,
      sunset: riseSet.sunset,
      ayanamsaDegrees: ayanamsaDegrees,
      ritu: PanchangamValue(primary: _ritu(sunLongitude)),
      tamilYear: PanchangamValue(primary: _tamilYear(day)),
      solarMonth: PanchangamValue(primary: _solarSign(sunLongitude)),
      lunarMonth: PanchangamValue(
        primary: TamilSolarCalendar.monthFromSunLongitude(sunLongitude),
      ),
      isShuklaPaksha: isShukla,
    );
  }

  static ({String name, int pada}) _nakshatraFromMoon(double moonLongitude) {
    final normalized = _normalize(moonLongitude);
    final index = (normalized / _nakshatraSpan).floor() % 27;
    final offset = normalized - (index * _nakshatraSpan);
    final pada = (offset / (_nakshatraSpan / 4)).floor().clamp(0, 3) + 1;
    return (name: PanchangaConstants.nakshatraNames[index], pada: pada);
  }

  static String _tithiFromElongation(double elongation) {
    final index = (elongation / _tithiSpan).floor().clamp(0, 29);
    final withinHalf = index % 15;
    return PanchangaConstants.tithiNames[withinHalf];
  }

  static String _tithiLabel(String tithi, bool isShukla) {
    final prefix = isShukla ? 'Shukla' : 'Krishna';
    return '$prefix $tithi';
  }

  static String _yogaFromLongitudes(double sunLongitude, double moonLongitude) {
    final sum = _normalize(sunLongitude + moonLongitude);
    final index = (sum / _yogaSpan).floor() % 27;
    return PanchangaConstants.yogaNames[index];
  }

  static String _karanaFromElongation(double elongation) {
    final index = (elongation / _karanaSpan).floor() % 11;
    return PanchangaConstants.karanaNames[index];
  }

  static PanchangamTimeRange _segmentRange(
    RiseSetTimes riseSet,
    int weekday,
    Map<int, int> partTable,
  ) {
    final part = partTable[weekday] ?? 1;
    final dayDuration = riseSet.sunset.difference(riseSet.sunrise);
    final partDuration = Duration(
      microseconds: dayDuration.inMicroseconds ~/ 8,
    );
    final start = riseSet.sunrise.add(partDuration * (part - 1));
    final end = riseSet.sunrise.add(partDuration * part);
    return PanchangamTimeRange(start: start, end: end);
  }

  static PanchangamTimeRange _brahmaMuhurta(DateTime sunrise) {
    return PanchangamTimeRange(
      start: sunrise.subtract(const Duration(minutes: 96)),
      end: sunrise.subtract(const Duration(minutes: 48)),
    );
  }

  static PanchangamValue _weekdayValue(DateTime day) {
    const names = <String>[
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return PanchangamValue(primary: names[day.weekday - 1]);
  }

  static String _ritu(double sunLongitude) {
    final signIndex = (sunLongitude / 30).floor() % 12;
    if (signIndex == 0 || signIndex == 1) {
      return 'Shishira';
    }
    if (signIndex == 2 || signIndex == 3) {
      return 'Vasanta';
    }
    if (signIndex == 4 || signIndex == 5) {
      return 'Grishma';
    }
    if (signIndex == 6 || signIndex == 7) {
      return 'Varsha';
    }
    if (signIndex == 8 || signIndex == 9) {
      return 'Sharad';
    }
    return 'Hemanta';
  }

  static String _solarSign(double sunLongitude) {
    const signs = <String>[
      'Mesha',
      'Vrishabha',
      'Mithuna',
      'Karka',
      'Simha',
      'Kanya',
      'Tula',
      'Vrischika',
      'Dhanu',
      'Makara',
      'Kumbha',
      'Meena',
    ];
    return signs[(sunLongitude / 30).floor() % 12];
  }

  static String _tamilYear(DateTime date) {
    const years = <String>[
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
    final index = (date.year - 1987 + 60) % 60;
    return years[index];
  }

  static String _syllablesForNakshatra(String nakshatra) {
    const map = <String, String>{
      'Pushya': 'Hu, He, Ho',
      'Ashwini': 'Chu, Che, Cho, La',
      'Bharani': 'Li, Lu, Le, Lo',
    };
    return map[nakshatra] ?? '—';
  }

  static String? _formatEnd(DateTime? end) {
    if (end == null) {
      return null;
    }
    final day = end.day.toString().padLeft(2, '0');
    final month = _monthShort(end.month);
    final year = end.year;
    final hour = end.hour.toString().padLeft(2, '0');
    final minute = end.minute.toString().padLeft(2, '0');
    final second = end.second.toString().padLeft(2, '0');
    return '$day-$month-$year $hour:$minute:$second';
  }

  static String _monthShort(int month) {
    const months = <String>[
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    return months[month - 1];
  }

  static double _normalize(double degrees) {
    var value = degrees % 360;
    if (value < 0) {
      value += 360;
    }
    return value;
  }
}
