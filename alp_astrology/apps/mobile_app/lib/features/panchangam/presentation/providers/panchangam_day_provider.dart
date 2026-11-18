import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'panchangam_hora_provider.dart';
import 'panchangam_pancha_pakshi_provider.dart';

/// Panchangam day calculator instance.
final panchangamCalculatorProvider = Provider<PanchangamCalculator>(
  (ref) => const PanchangamCalculator(),
);

final tamilSolarMonthServiceProvider = Provider<TamilSolarMonthService>(
  (ref) => TamilSolarMonthService(ref.read(swissEphemerisServiceProvider)),
);

/// Full Panchangam details for the selected day.
final panchangamDayProvider =
    FutureProvider.family<PanchangamDayResult, PanchangamTimingsKey>(
        (ref, key) async {
  ref.keepAlive();
  final horaFuture = ref.watch(panchangamHoraProvider(key).future);
  final pakshiFuture = ref.watch(panchangamPanchaPakshiProvider(key).future);
  final hora = await horaFuture;
  final pakshi = await pakshiFuture;
  final riseSet = hora.riseSet;

  final ephemeris = ref.read(swissEphemerisServiceProvider);
  final calculator = ref.read(panchangamCalculatorProvider);
  final place = key.resolvedPlace;

  final timezoneOffset = EphemerisBirthInput.resolveTimezoneOffsetHours(
    place.timezone,
  );
  final day = DateTime(key.date.year, key.date.month, key.date.day);

  Future<({double sun, double moon})> longitudesAt(DateTime local) async {
    final input = EphemerisBirthInput(
      dateOfBirth: DateTime(local.year, local.month, local.day),
      timeOfBirthHour: local.hour,
      timeOfBirthMinute: local.minute,
      timeOfBirthSecond: local.second,
      latitude: place.latitude,
      longitude: place.longitude,
      timezone: place.timezone,
      timezoneOffsetHours: timezoneOffset,
    );
    final results = await Future.wait([
      ephemeris.calculatePlanetPosition(input, planetName: 'Sun'),
      ephemeris.calculatePlanetPosition(input, planetName: 'Moon'),
    ]);
    return (sun: results[0].longitude, moon: results[1].longitude);
  }

  Future<double> moonLongitudeAt(DateTime local) async {
    final input = EphemerisBirthInput(
      dateOfBirth: DateTime(local.year, local.month, local.day),
      timeOfBirthHour: local.hour,
      timeOfBirthMinute: local.minute,
      timeOfBirthSecond: local.second,
      latitude: place.latitude,
      longitude: place.longitude,
      timezone: place.timezone,
      timezoneOffsetHours: timezoneOffset,
    );
    final moon = await ephemeris.calculatePlanetPosition(input, planetName: 'Moon');
    return moon.longitude;
  }

  final evaluationMoment = key.moment ?? riseSet.sunrise;
  final evaluationLongitudes = key.moment != null
      ? await longitudesAt(key.moment!)
      : await longitudesAt(riseSet.sunrise);
  final evaluationInput = EphemerisBirthInput(
    dateOfBirth: DateTime(
      evaluationMoment.year,
      evaluationMoment.month,
      evaluationMoment.day,
    ),
    timeOfBirthHour: evaluationMoment.hour,
    timeOfBirthMinute: evaluationMoment.minute,
    timeOfBirthSecond: evaluationMoment.second,
    latitude: place.latitude,
    longitude: place.longitude,
    timezone: place.timezone,
    timezoneOffsetHours: timezoneOffset,
  );

  final horaLord =
      HoraCalculator.slotAt(result: hora, time: evaluationMoment)?.lord ??
          (hora.dayHoras.isEmpty ? '—' : hora.dayHoras.first.lord);

  final searchEnd = evaluationMoment.add(const Duration(hours: 36));

  final results = await Future.wait([
    ephemeris.getAyanamsaDegrees(evaluationInput),
    _findNakshatraEnd(
      start: evaluationMoment,
      end: searchEnd,
      currentMoon: evaluationLongitudes.moon,
      moonLongitudeAt: moonLongitudeAt,
    ),
    _findNakshatraStart(
      riseSet: riseSet,
      currentMoon: evaluationLongitudes.moon,
      moonLongitudeAt: moonLongitudeAt,
      referenceMoment: evaluationMoment,
    ),
    _findTithiEnd(
      start: evaluationMoment,
      end: searchEnd,
      currentSun: evaluationLongitudes.sun,
      currentMoon: evaluationLongitudes.moon,
      longitudesAt: longitudesAt,
    ),
    _findYogaEnd(
      start: evaluationMoment,
      end: searchEnd,
      currentSun: evaluationLongitudes.sun,
      currentMoon: evaluationLongitudes.moon,
      longitudesAt: longitudesAt,
    ),
    _findKaranaEnd(
      start: evaluationMoment,
      end: searchEnd,
      currentSun: evaluationLongitudes.sun,
      currentMoon: evaluationLongitudes.moon,
      longitudesAt: longitudesAt,
    ),
    ref.read(tamilSolarMonthServiceProvider).resolve(
          sunrise: riseSet.sunrise,
          place: evaluationInput,
        ),
  ]);

  final ayanamsa = results[0] as double;
  final nakshatraEnd = results[1] as DateTime?;
  final nakshatraStart = results[2] as DateTime?;
  final tithiEnd = results[3] as DateTime?;
  final yogaEnd = results[4] as DateTime?;
  final karanaEnd = results[5] as DateTime?;
  final tamilSolar = results[6] as TamilSolarMonthResult;

  return calculator.build(
    date: evaluationMoment,
    riseSet: riseSet,
    sunLongitude: evaluationLongitudes.sun,
    moonLongitude: evaluationLongitudes.moon,
    ayanamsaDegrees: ayanamsa,
    panchaPakshi: pakshi,
    horaLord: horaLord,
    tamilSolarDay: tamilSolar.day,
    tamilSolarMonth: tamilSolar.monthName,
    tamilYear: tamilSolar.yearName,
    nakshatraStart: nakshatraStart,
    nakshatraEnd: nakshatraEnd,
    tithiEnd: tithiEnd,
    yogaEnd: yogaEnd,
    karanaEnd: karanaEnd,
  );
});

Future<DateTime?> _findNakshatraStart({
  required RiseSetTimes riseSet,
  required double currentMoon,
  required Future<double> Function(DateTime local) moonLongitudeAt,
  DateTime? referenceMoment,
}) async {
  const span = 360 / 27;
  final currentIndex = (currentMoon / span).floor() % 27;
  final base = referenceMoment ?? riseSet.sunrise;
  final dayLength = riseSet.nextSunrise.difference(riseSet.sunrise);
  final searchStart = base.subtract(dayLength.inHours > 0 ? dayLength : const Duration(hours: 24));

  Future<int> nakshatraIndexAt(DateTime sample) async {
    final moon = await moonLongitudeAt(sample);
    return (_normalize(moon) / span).floor() % 27;
  }

  if (await nakshatraIndexAt(base) != currentIndex) {
    return null;
  }
  if (await nakshatraIndexAt(searchStart) == currentIndex) {
    return searchStart;
  }

  var low = searchStart;
  var high = base;
  while (high.difference(low).inMinutes > 1) {
    final mid = low.add(Duration(
      microseconds: high.difference(low).inMicroseconds ~/ 2,
    ));
    if (await nakshatraIndexAt(mid) == currentIndex) {
      high = mid;
    } else {
      low = mid;
    }
  }
  return high;
}

Future<DateTime?> _findNakshatraEnd({
  required DateTime start,
  required DateTime end,
  required double currentMoon,
  required Future<double> Function(DateTime local) moonLongitudeAt,
}) {
  final span = 360 / 27;
  final currentIndex = (currentMoon / span).floor();
  final boundary = (currentIndex + 1) * span;
  return _findMoonBoundary(
    start: start,
    end: end,
    boundary: boundary,
    moonLongitudeAt: moonLongitudeAt,
  );
}

Future<DateTime?> _findTithiEnd({
  required DateTime start,
  required DateTime end,
  required double currentSun,
  required double currentMoon,
  required Future<({double sun, double moon})> Function(DateTime local)
      longitudesAt,
}) {
  final elongation = _normalize(currentMoon - currentSun);
  final currentIndex = (elongation / 12).floor();
  final boundary = (currentIndex + 1) * 12.0;
  return _findElongationBoundary(
    start: start,
    end: end,
    boundary: boundary,
    longitudesAt: longitudesAt,
  );
}

Future<DateTime?> _findYogaEnd({
  required DateTime start,
  required DateTime end,
  required double currentSun,
  required double currentMoon,
  required Future<({double sun, double moon})> Function(DateTime local)
      longitudesAt,
}) {
  final sum = _normalize(currentSun + currentMoon);
  final span = 360 / 27;
  final currentIndex = (sum / span).floor();
  final boundary = (currentIndex + 1) * span;
  return _findYogaBoundary(
    start: start,
    end: end,
    boundary: boundary,
    longitudesAt: longitudesAt,
  );
}

Future<DateTime?> _findKaranaEnd({
  required DateTime start,
  required DateTime end,
  required double currentSun,
  required double currentMoon,
  required Future<({double sun, double moon})> Function(DateTime local)
      longitudesAt,
}) {
  final elongation = _normalize(currentMoon - currentSun);
  final currentIndex = (elongation / 6).floor();
  final boundary = (currentIndex + 1) * 6.0;
  return _findElongationBoundary(
    start: start,
    end: end,
    boundary: boundary,
    longitudesAt: longitudesAt,
  );
}

Future<DateTime?> _findMoonBoundary({
  required DateTime start,
  required DateTime end,
  required double boundary,
  required Future<double> Function(DateTime local) moonLongitudeAt,
}) async {
  return _binarySearch(
    start: start,
    end: end,
    test: (sample) async {
      final moon = await moonLongitudeAt(sample);
      return _normalize(moon) >= boundary % 360;
    },
  );
}

Future<DateTime?> _findElongationBoundary({
  required DateTime start,
  required DateTime end,
  required double boundary,
  required Future<({double sun, double moon})> Function(DateTime local)
      longitudesAt,
}) async {
  return _binarySearch(
    start: start,
    end: end,
    test: (sample) async {
      final coords = await longitudesAt(sample);
      final elongation = _normalize(coords.moon - coords.sun);
      return elongation >= boundary % 360;
    },
  );
}

Future<DateTime?> _findYogaBoundary({
  required DateTime start,
  required DateTime end,
  required double boundary,
  required Future<({double sun, double moon})> Function(DateTime local)
      longitudesAt,
}) async {
  return _binarySearch(
    start: start,
    end: end,
    test: (sample) async {
      final coords = await longitudesAt(sample);
      final sum = _normalize(coords.sun + coords.moon);
      return sum >= boundary % 360;
    },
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

double _normalize(double degrees) {
  var value = degrees % 360;
  if (value < 0) {
    value += 360;
  }
  return value;
}
