import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../panchangam/presentation/models/panchangam_place.dart';
import '../../../settings/presentation/controllers/app_calculation_preferences_controller.dart';
import '../../domain/entities/birth_details.dart';

/// Cache key for hora lord at a horoscope event instant.
@immutable
class HoroscopeHoraQuery {
  const HoroscopeHoraQuery({
    required this.birthDetails,
    required this.eventMoment,
    required this.horaFormula,
    required this.sunriseMethod,
  });

  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final String horaFormula;
  final String sunriseMethod;

  @override
  bool operator ==(Object other) {
    return other is HoroscopeHoraQuery &&
        other.birthDetails == birthDetails &&
        other.eventMoment == eventMoment &&
        other.horaFormula == horaFormula &&
        other.sunriseMethod == sunriseMethod;
  }

  @override
  int get hashCode => Object.hash(
        birthDetails,
        eventMoment,
        horaFormula,
        sunriseMethod,
      );
}

final horoscopeSunriseServiceProvider = Provider<SunriseService>(
  (ref) => SunriseService(SwissEphemerisService()),
);

final horoscopeHoraLordProvider =
    FutureProvider.family<String?, HoroscopeHoraQuery>((ref, query) async {
  final defaultPlace = PanchangamPlace.defaultPlace;
  final latitude = query.birthDetails.latitude ?? defaultPlace.latitude;
  final longitude = query.birthDetails.longitude ?? defaultPlace.longitude;
  final timezone = query.birthDetails.timezone.isNotEmpty
      ? query.birthDetails.timezone
      : defaultPlace.timezone;
  final timezoneOffset = EphemerisBirthInput.resolveTimezoneOffsetHours(
    timezone,
  );

  final day = DateTime(
    query.eventMoment.year,
    query.eventMoment.month,
    query.eventMoment.day,
  );

  final riseSet = await ref.read(horoscopeSunriseServiceProvider).calculate(
        date: day,
        latitude: latitude,
        longitude: longitude,
        timezoneOffsetHours: timezoneOffset,
        sunriseMethod: query.sunriseMethod,
      );

  final hora = const HoraCalculator().calculate(
    date: day,
    riseSet: riseSet,
    formula: query.horaFormula,
  );

  return HoraCalculator.slotAt(
    result: hora,
    time: query.eventMoment,
  )?.lord;
});
