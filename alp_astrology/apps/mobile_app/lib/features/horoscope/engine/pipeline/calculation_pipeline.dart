import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../adapters/engine_adapter.dart';
import '../contracts/astrology_engine.dart';

/// Orchestrates horoscope calculation through an injected [AstrologyEngine].
class CalculationPipeline {
  /// Creates [CalculationPipeline].
  const CalculationPipeline({
    required AstrologyEngine engine,
    required EngineAdapter adapter,
  })  : _engine = engine,
        _adapter = adapter;

  final AstrologyEngine _engine;
  final EngineAdapter _adapter;

  /// Executes calculation and returns a UI-ready [HoroscopeResult].
  Future<HoroscopeResult> execute(BirthDetails birthDetails) async {
    final request = _adapter.fromBirthDetails(birthDetails);
    final result = await _engine.calculate(request);
    return _adapter.toHoroscopeResult(request: request, result: result);
  }
}
