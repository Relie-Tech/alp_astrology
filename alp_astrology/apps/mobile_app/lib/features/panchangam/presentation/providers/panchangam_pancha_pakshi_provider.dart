import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'panchangam_hora_provider.dart';

/// Pancha Pakshi calculator instance.
final panchaPakshiCalculatorProvider = Provider<PanchaPakshiCalculator>(
  (ref) => const PanchaPakshiCalculator(),
);

/// Pancha Pakshi yama grid for the selected Panchangam day.
final panchangamPanchaPakshiProvider =
    FutureProvider.family<PanchaPakshiResult, PanchangamTimingsKey>(
        (ref, key) async {
  ref.keepAlive();
  final riseSet = await ref.watch(panchangamRiseSetProvider(key).future);
  final ephemeris = ref.read(swissEphemerisServiceProvider);
  final calculator = ref.read(panchaPakshiCalculatorProvider);
  final place = key.resolvedPlace;
  final timezoneOffset = EphemerisBirthInput.resolveTimezoneOffsetHours(
    place.timezone,
  );

  final day = DateTime(key.date.year, key.date.month, key.date.day);
  final sunriseLocal = riseSet.sunrise;
  final utc = sunriseLocal.subtract(
    Duration(minutes: (timezoneOffset * 60).round()),
  );

  final input = EphemerisBirthInput(
    dateOfBirth: day,
    timeOfBirthHour: utc.hour,
    timeOfBirthMinute: utc.minute,
    timeOfBirthSecond: utc.second,
    latitude: place.latitude,
    longitude: place.longitude,
    timezone: place.timezone,
    timezoneOffsetHours: timezoneOffset,
  );

  final sunMoon = await Future.wait([
    ephemeris.calculatePlanetPosition(input, planetName: 'Sun'),
    ephemeris.calculatePlanetPosition(input, planetName: 'Moon'),
  ]);

  final isShukla = isShuklaPakshaFromLongitudes(
    sunLongitude: sunMoon[0].longitude,
    moonLongitude: sunMoon[1].longitude,
  );

  return calculator.calculate(
    date: day,
    riseSet: riseSet,
    isShuklaPaksha: isShukla,
  );
});
