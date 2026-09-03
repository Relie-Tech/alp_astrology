import '../models/ephemeris_birth_input.dart';
import '../utils/tamil_solar_calendar.dart';
import 'sunrise_service.dart';
import 'swiss_ephemeris_service.dart';

/// Tamil solar month + day from Swiss Ephemeris sidereal Sun at sankranti.
///
/// Day 1 follows the traditional 13-ghatika rule used by Tamil panchangams:
/// sankranti at/before sunrise + 13 ghatikas → that civil date is day 1;
/// otherwise the next civil date is day 1.
class TamilSolarMonthService {
  TamilSolarMonthService(
    this._ephemeris, {
    SunriseService? sunriseService,
  }) : _sunriseService = sunriseService ?? SunriseService(_ephemeris);

  final SwissEphemerisService _ephemeris;
  final SunriseService _sunriseService;

  /// Resolves Tamil solar month name, day, and year at [sunrise] for [place].
  Future<TamilSolarMonthResult> resolve({
    required DateTime sunrise,
    required EphemerisBirthInput place,
  }) async {
    final sunLongitude = await _sunLongitudeAt(sunrise, place);
    final signAtSunrise = (sunLongitude / 30).floor() % 12;
    final calendarDay = DateTime(sunrise.year, sunrise.month, sunrise.day);
    final searchBefore = calendarDay.add(const Duration(days: 1));

    _MonthStart? best;
    for (final delta in <int>[-1, 0, 1]) {
      final signIndex = (signAtSunrise + delta + 12) % 12;
      final ingress = await _findLastEntryBefore(
        before: searchBefore,
        signIndex: signIndex,
        place: place,
      );
      if (ingress == null) {
        continue;
      }

      final sunriseOnSankrantiDay = await _sunriseOnCalendarDay(
        date: ingress,
        place: place,
      );
      final dayOne = TamilSolarCalendar.dayOneDate(
        sankranti: ingress,
        sunriseOnSankrantiDay: sunriseOnSankrantiDay,
      );
      if (calendarDay.isBefore(dayOne)) {
        continue;
      }

      final candidate = _MonthStart(
        signIndex: signIndex,
        dayOne: dayOne,
        sankranti: ingress,
      );
      if (best == null || dayOne.isAfter(best.dayOne)) {
        best = candidate;
      }
    }

    if (best == null) {
      throw StateError(
        'Could not resolve Tamil solar month for $calendarDay.',
      );
    }

    final day = TamilSolarCalendar.dayNumber(
      dayOne: best.dayOne,
      sunrise: sunrise,
    );
    final yearName = await _tamilYearName(
      calendarDay: calendarDay,
      place: place,
    );

    return TamilSolarMonthResult(
      monthName: TamilSolarCalendar.monthNames[best.signIndex],
      day: day,
      yearName: yearName,
      sunLongitude: sunLongitude,
      sankranti: best.sankranti,
      dayOne: best.dayOne,
    );
  }

  Future<String> _tamilYearName({
    required DateTime calendarDay,
    required EphemerisBirthInput place,
  }) async {
    var searchBefore = calendarDay.add(const Duration(days: 1));
    for (var attempt = 0; attempt < 3; attempt++) {
      // Chithirai can be up to ~11 months before the calendar day (e.g. late
      // Panguni), so look back a full year — not just ~45 days.
      final meshaIngress = await _findLastEntryBefore(
        before: searchBefore,
        signIndex: 0,
        place: place,
        maxLookbackDays: 400,
      );
      if (meshaIngress == null) {
        break;
      }

      final sunriseOnMeshaDay = await _sunriseOnCalendarDay(
        date: meshaIngress,
        place: place,
      );
      final chithiraiDayOne = TamilSolarCalendar.dayOneDate(
        sankranti: meshaIngress,
        sunriseOnSankrantiDay: sunriseOnMeshaDay,
      );
      if (!calendarDay.isBefore(chithiraiDayOne)) {
        return TamilSolarCalendar.yearNameForChithiraiYear(chithiraiDayOne.year);
      }
      searchBefore = meshaIngress;
    }

    return TamilSolarCalendar.yearNameForChithiraiYear(calendarDay.year - 1);
  }

  Future<DateTime> _sunriseOnCalendarDay({
    required DateTime date,
    required EphemerisBirthInput place,
  }) async {
    final riseSet = await _sunriseService.calculate(
      date: DateTime(date.year, date.month, date.day),
      latitude: place.latitude,
      longitude: place.longitude,
      timezoneOffsetHours: place.resolvedTimezoneOffsetHours,
    );
    return riseSet.sunrise;
  }

  Future<double> _sunLongitudeAt(
    DateTime local,
    EphemerisBirthInput place,
  ) async {
    final positions = await _ephemeris.calculatePlanetaryLongitudes(
      _inputAt(local, place),
    );
    final sun = positions.firstWhere((entry) => entry.planetName == 'Sun');
    return sun.longitude;
  }

  EphemerisBirthInput _inputAt(DateTime local, EphemerisBirthInput place) {
    return EphemerisBirthInput(
      dateOfBirth: DateTime(local.year, local.month, local.day),
      timeOfBirthHour: local.hour,
      timeOfBirthMinute: local.minute,
      timeOfBirthSecond: local.second,
      latitude: place.latitude,
      longitude: place.longitude,
      timezone: place.timezone,
      timezoneOffsetHours: place.resolvedTimezoneOffsetHours,
    );
  }

  /// Last moment sidereal Sun entered [signIndex] at or before [before].
  Future<DateTime?> _findLastEntryBefore({
    required DateTime before,
    required int signIndex,
    required EphemerisBirthInput place,
    int maxLookbackDays = 45,
  }) async {
    var high = before;
    if (!await _sunInSign(before, signIndex, place)) {
      DateTime? inSignSample;
      for (var i = 1; i <= maxLookbackDays; i++) {
        final sample = before.subtract(Duration(days: i));
        if (await _sunInSign(sample, signIndex, place)) {
          inSignSample = sample;
          break;
        }
      }
      if (inSignSample == null) {
        return null;
      }
      high = inSignSample;
    }

    var searchStart = high.subtract(const Duration(days: 32));
    while (await _sunInSign(searchStart, signIndex, place)) {
      final earlier = searchStart.subtract(const Duration(days: 32));
      if (earlier.isAtSameMomentAs(searchStart)) {
        break;
      }
      searchStart = earlier;
      if (before.difference(searchStart).inDays > maxLookbackDays + 40) {
        break;
      }
    }

    if (await _sunInSign(searchStart, signIndex, place)) {
      return null;
    }

    return _binarySearchSignIngress(
      start: searchStart,
      end: high,
      signIndex: signIndex,
      place: place,
    );
  }

  Future<bool> _sunInSign(
    DateTime sample,
    int signIndex,
    EphemerisBirthInput place,
  ) async {
    final longitude = await _sunLongitudeAt(sample, place);
    return (longitude / 30).floor() % 12 == signIndex;
  }

  Future<DateTime?> _binarySearchSignIngress({
    required DateTime start,
    required DateTime end,
    required int signIndex,
    required EphemerisBirthInput place,
  }) async {
    return _binarySearch(
      start: start,
      end: end,
      test: (sample) => _sunInSign(sample, signIndex, place),
    );
  }

  Future<DateTime?> _binarySearch({
    required DateTime start,
    required DateTime end,
    required Future<bool> Function(DateTime sample) test,
  }) async {
    var low = start;
    var high = end;

    if (!await test(high)) {
      return null;
    }
    if (await test(low.add(const Duration(minutes: 1)))) {
      return null;
    }

    while (high.difference(low).inMinutes > 1) {
      final mid = low.add(Duration(
        microseconds: high.difference(low).inMicroseconds ~/ 2,
      ));
      if (await test(mid)) {
        high = mid;
      } else {
        low = mid;
      }
    }
    return high;
  }
}

class _MonthStart {
  const _MonthStart({
    required this.signIndex,
    required this.dayOne,
    required this.sankranti,
  });

  final int signIndex;
  final DateTime dayOne;
  final DateTime sankranti;
}

/// Tamil solar month resolved via Swiss Ephemeris.
class TamilSolarMonthResult {
  const TamilSolarMonthResult({
    required this.monthName,
    required this.day,
    required this.yearName,
    required this.sunLongitude,
    required this.sankranti,
    required this.dayOne,
  });

  final String monthName;
  final int day;
  final String yearName;
  final double sunLongitude;
  final DateTime sankranti;
  final DateTime dayOne;
}
