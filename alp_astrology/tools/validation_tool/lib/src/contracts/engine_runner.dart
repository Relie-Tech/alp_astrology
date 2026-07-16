import '../models/validation_dataset.dart';

/// Contract to execute engine calculation for a dataset.
abstract class EngineRunner {
  /// Runs the engine for the dataset and returns normalized output map.
  Future<Map<String, Object?>> run(ValidationDataset dataset);
}

