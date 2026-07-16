import 'package:alp_engine/alp_engine.dart';

import '../models/engine_calculation_request.dart';

/// Maps app engine requests to [EphemerisBirthInput].
class EphemerisBirthInputMapper {
  const EphemerisBirthInputMapper._();

  /// Converts [EngineCalculationRequest] into ephemeris birth input.
  static EphemerisBirthInput fromEngineRequest(EngineCalculationRequest request) {
    final timezone = _resolveTimezone(request);

    return EphemerisBirthInput(
      dateOfBirth: request.dateOfBirth,
      timeOfBirthHour: request.timeOfBirth.hour,
      timeOfBirthMinute: request.timeOfBirth.minute,
      timeOfBirthSecond: request.timeOfBirth.second,
      latitude: request.latitude ?? 0,
      longitude: request.longitude ?? 0,
      timezone: timezone,
    );
  }

  static String _resolveTimezone(EngineCalculationRequest request) {
    final timezone = request.timezone.trim();
    if (timezone.isNotEmpty) {
      return timezone;
    }

    if (request.country.trim().toLowerCase() == 'india') {
      return 'Asia/Kolkata';
    }

    throw ArgumentError(
      'Timezone is required for horoscope calculation.',
    );
  }
}
