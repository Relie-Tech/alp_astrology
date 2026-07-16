import '../adapters/engine_adapter.dart';
import '../contracts/astrology_engine.dart';
import '../engines/real_astrology_engine.dart';
import '../pipeline/horoscope_calculation_pipeline.dart';
import 'engine_type.dart';

/// Creates astrology engine implementations for dependency injection.
class EngineFactory {
  /// Creates [EngineFactory].
  const EngineFactory();

  /// Builds an [AstrologyEngine] for [type].
  AstrologyEngine create({
    required EngineType type,
    EngineAdapter adapter = const EngineAdapter(),
    HoroscopeCalculationPipeline? pipeline,
  }) {
    switch (type) {
      case EngineType.mock:
      case EngineType.real:
        final horoscopePipeline =
            pipeline ?? HoroscopeCalculationPipeline.production();
        return RealAstrologyEngine(
          pipeline: horoscopePipeline,
          adapter: adapter,
        );
    }
  }
}
