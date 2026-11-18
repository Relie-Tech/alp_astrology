import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/panchangam_place.dart';

/// Cache key for Panchangam day timings (date + calculation prefs).
@immutable
class PanchangamTimingsKey {
  /// Creates [PanchangamTimingsKey].
  const PanchangamTimingsKey({
    required this.date,
    required this.formula,
    required this.sunriseMethod,
    this.place,
    this.moment,
  });

  /// Selected calendar day (date-only).
  final DateTime date;

  /// Hora formula preference id.
  final String formula;

  /// Sunrise disc method preference id.
  final String sunriseMethod;

  /// Optional place override; defaults to Chennai when null.
  final PanchangamPlace? place;

  /// Optional exact moment (e.g. birth time) for calculating momentary Panchanga limbs.
  final DateTime? moment;

  PanchangamPlace get resolvedPlace => place ?? PanchangamPlace.defaultPlace;

  @override
  bool operator ==(Object other) {
    return other is PanchangamTimingsKey &&
        other.date.year == date.year &&
        other.date.month == date.month &&
        other.date.day == date.day &&
        other.formula == formula &&
        other.sunriseMethod == sunriseMethod &&
        other.place == place &&
        other.moment == moment;
  }

  @override
  int get hashCode => Object.hash(
        date.year,
        date.month,
        date.day,
        formula,
        sunriseMethod,
        place,
        moment,
      );
}

/// Shared Swiss Ephemeris service for Panchangam timings.
final swissEphemerisServiceProvider = Provider<SwissEphemerisService>(
  (ref) => SwissEphemerisService(),
);

/// Sunrise / sunset calculator backed by Sweph.
final sunriseServiceProvider = Provider<SunriseService>(
  (ref) => SunriseService(ref.watch(swissEphemerisServiceProvider)),
);

/// Traditional hora slot builder.
final horaCalculatorProvider = Provider<HoraCalculator>(
  (ref) => const HoraCalculator(),
);

/// Panchangam day timings: sunrise, sunset, and hora timetable.
final panchangamHoraProvider =
    FutureProvider.family<HoraCalculationResult, PanchangamTimingsKey>(
        (ref, key) async {
  ref.keepAlive();
  final day = DateTime(key.date.year, key.date.month, key.date.day);
  final sunriseService = ref.read(sunriseServiceProvider);
  final horaCalculator = ref.read(horaCalculatorProvider);
  final place = key.resolvedPlace;
  final timezoneOffset = EphemerisBirthInput.resolveTimezoneOffsetHours(
    place.timezone,
  );

  final riseSet = await sunriseService.calculate(
    date: day,
    latitude: place.latitude,
    longitude: place.longitude,
    timezoneOffsetHours: timezoneOffset,
    sunriseMethod: key.sunriseMethod,
  );

  return horaCalculator.calculate(
    date: day,
    riseSet: riseSet,
    formula: key.formula,
  );
});

/// Sunrise and sunset only (for Panchangam grid).
final panchangamRiseSetProvider =
    FutureProvider.family<RiseSetTimes, PanchangamTimingsKey>((ref, key) async {
  ref.keepAlive();
  final result = await ref.watch(panchangamHoraProvider(key).future);
  return result.riseSet;
});

PanchangamTimingsKey panchangamTimingsKey({
  required DateTime selectedDate,
  required String formula,
  required String sunriseMethod,
  PanchangamPlace? place,
  DateTime? moment,
}) {
  return PanchangamTimingsKey(
    date: DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    ),
    formula: formula,
    sunriseMethod: sunriseMethod,
    place: place,
    moment: moment,
  );
}
