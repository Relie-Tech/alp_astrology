import '../models/engine_calculation_request.dart';
import '../models/engine_calculation_result.dart';

/// Contract for astrology calculation engines.
abstract class AstrologyEngine {
  /// Runs a horoscope calculation for [request].
  Future<EngineCalculationResult> calculate(EngineCalculationRequest request);
}
