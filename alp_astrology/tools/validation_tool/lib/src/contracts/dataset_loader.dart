import '../models/validation_dataset.dart';

/// Contract to load validation datasets from storage.
abstract class DatasetLoader {
  /// Loads all datasets from the configured source.
  Future<List<ValidationDataset>> loadDatasets();
}

