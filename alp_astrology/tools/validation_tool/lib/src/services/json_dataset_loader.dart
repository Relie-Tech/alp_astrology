import '../contracts/dataset_loader.dart';
import '../models/validation_dataset.dart';

/// Placeholder json dataset loader architecture.
class JsonDatasetLoader implements DatasetLoader {
  /// Creates [JsonDatasetLoader].
  const JsonDatasetLoader({
    required this.datasetDirectoryPath,
    this.filePattern = 'sample_*.json',
  });

  /// Directory containing dataset json files.
  final String datasetDirectoryPath;

  /// File name pattern used to discover datasets.
  final String filePattern;

  @override
  Future<List<ValidationDataset>> loadDatasets() {
    throw UnimplementedError(
      'Dataset loading IO implementation is not added yet.',
    );
  }
}

