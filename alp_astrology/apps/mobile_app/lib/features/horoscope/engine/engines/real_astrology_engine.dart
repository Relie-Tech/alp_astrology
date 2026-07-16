import '../adapters/engine_adapter.dart';
import '../contracts/astrology_engine.dart';
import '../models/engine_calculation_request.dart';
import '../models/engine_calculation_result.dart';
import '../pipeline/horoscope_calculation_pipeline.dart';

/// Production astrology engine backed by calculator pipeline architecture.
class RealAstrologyEngine implements AstrologyEngine {
  /// Creates [RealAstrologyEngine].
  const RealAstrologyEngine({
    required HoroscopeCalculationPipeline pipeline,
    required EngineAdapter adapter,
  })  : _pipeline = pipeline,
        _adapter = adapter;

  final HoroscopeCalculationPipeline _pipeline;
  final EngineAdapter _adapter;

  @override
  Future<EngineCalculationResult> calculate(
    EngineCalculationRequest request,
  ) async {
    final output = await _pipeline.execute(request);
    return _adapter.fromHoroscopeCalculationOutput(output);
  }
}
