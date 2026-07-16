/// Runtime configuration for validation execution.
class ValidationRunConfig {
  /// Creates an immutable [ValidationRunConfig].
  const ValidationRunConfig({
    required this.datasetDirectoryPath,
    this.outputDirectoryPath,
    this.filePattern = 'sample_*.json',
  });

  /// Directory path containing dataset json files.
  final String datasetDirectoryPath;

  /// Optional directory path where reports are exported.
  final String? outputDirectoryPath;

  /// Dataset file name pattern.
  final String filePattern;
}

