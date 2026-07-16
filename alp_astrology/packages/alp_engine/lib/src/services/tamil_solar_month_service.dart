import '../models/ephemeris_birth_input.dart';
import '../utils/tamil_solar_calendar.dart';
import 'swiss_ephemeris_service.dart';

/// Tamil solar month + day from Swiss Ephemeris sidereal Sun at sankranti.
class TamilSolarMonthService {
  const TamilSolarMonthService(this._ephemeris);

  final SwissEphemerisService _ephemeris;

  /// Resolves Tamil solar month name and day at [sunrise] for [place].
  Future<TamilSolarMonthResult> resolve({
    required DateTime sunrise,
    required EphemerisBirthInput place,
  }) async {
    final sunLongitude = await _sunLongitudeAt(sunrise, place);
    final month = TamilSolarCalendar.monthFromSunLongitude(sunLongitude);
    final signIndex = (sunLongitude / 30).floor() % 12;

    final ingress = await _findSignIngress(
      sunrise: sunrise,
      signIndex: signIndex,
      place: place,
    );

    if (ingress == null) {
      throw StateError(
        'Could not resolve Tamil solar sankranti for sign index $signIndex.',
      );
    }

    final day = TamilSolarCalendar.dayNumber(
      sankranti: ingress,
      sunrise: sunrise,
    );

    return TamilSolarMonthResult(
      monthName: month,
      day: day,
      sunLongitude: sunLongitude,
      sankranti: ingress,
    );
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

  Future<DateTime?> _findSignIngress({
    required DateTime sunrise,
    required int signIndex,
    required EphemerisBirthInput place,
  }) async {
    if (!await _sunInSign(sunrise, signIndex, place)) {
      return null;
    }

    var searchStart = sunrise.subtract(const Duration(days: 32));

    while (await _sunInSign(searchStart, signIndex, place)) {
      final earlier = searchStart.subtract(const Duration(days: 32));
      if (earlier.isAtSameMomentAs(searchStart)) {
        break;
      }
      searchStart = earlier;
      if (sunrise.difference(searchStart).inDays > 120) {
        break;
      }
    }

    if (await _sunInSign(searchStart, signIndex, place)) {
      return null;
    }

    return _binarySearchSignIngress(
      start: searchStart,
      end: sunrise,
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

/// Tamil solar month resolved via Swiss Ephemeris.
class TamilSolarMonthResult {
  const TamilSolarMonthResult({
    required this.monthName,
    required this.day,
    required this.sunLongitude,
    required this.sankranti,
  });

  final String monthName;
  final int day;
  final double sunLongitude;
  final DateTime sankranti;
}
