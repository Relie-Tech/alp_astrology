import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../models/engine_calculation_request.dart';
import '../models/engine_calculation_result.dart';
import '../models/horoscope_calculation_output.dart';

/// Maps between UI models and engine contracts.
class EngineAdapter {
  /// Creates [EngineAdapter].
  const EngineAdapter();

  /// Converts app [BirthDetails] into a neutral engine request.
  EngineCalculationRequest fromBirthDetails(BirthDetails details) {
    return EngineCalculationRequest(
      clientId: details.clientId,
      clientName: details.name,
      dateOfBirth: details.dateOfBirth,
      timeOfBirth: details.timeOfBirth,
      birthPlace: formatBirthPlace(details),
      country: details.country,
      state: details.state,
      city: details.city,
      latitude: details.latitude,
      longitude: details.longitude,
      timezone: details.timezone,
      dashaReferenceDate: details.dashaReferenceDate,
    );
  }

  /// Converts structured pipeline output into [EngineCalculationResult].
  EngineCalculationResult fromHoroscopeCalculationOutput(
    HoroscopeCalculationOutput output,
  ) {
    return EngineCalculationResult(output: output);
  }

  /// Converts engine output into a UI [HoroscopeResult].
  HoroscopeResult toHoroscopeResult({
    required EngineCalculationRequest request,
    required EngineCalculationResult result,
  }) {
    return HoroscopeResult(
      clientName: request.clientName,
      dateOfBirth: request.dateOfBirth,
      birthPlace: request.birthPlace,
      lagnam: result.lagnam,
      nakshatra: result.nakshatra,
      lagnamResult: result.lagnamResult,
      planetResult: result.planetResult,
      rasiChart: result.rasiChart,
      navamsaResult: result.navamsaResult,
      navamsaChart: result.navamsaChart,
      nakshatraResult: result.nakshatraResult,
      dashaResult: result.dashaResult,
      mandiLongitude: result.mandiLongitude,
    );
  }

  /// Formats birth place from app birth details.
  String formatBirthPlace(BirthDetails details) {
    final parts = <String>[
      details.city.trim(),
      details.state.trim(),
      details.country.trim(),
    ].where((part) => part.isNotEmpty);

    return parts.join(', ');
  }
}
