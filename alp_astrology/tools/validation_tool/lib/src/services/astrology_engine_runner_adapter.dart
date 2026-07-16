import '../contracts/engine_runner.dart';
import '../models/validation_dataset.dart';

/// Adapter architecture to call ALP engine and normalize output.
class AstrologyEngineRunnerAdapter implements EngineRunner {
  /// Creates [AstrologyEngineRunnerAdapter].
  const AstrologyEngineRunnerAdapter();

  @override
  Future<Map<String, Object?>> run(ValidationDataset dataset) {
    throw UnimplementedError(
      'Engine invocation integration is not implemented yet.',
    );
  }
}

