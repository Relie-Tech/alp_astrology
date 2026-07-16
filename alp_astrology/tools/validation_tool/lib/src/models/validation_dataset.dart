/// Normalized validation dataset input model.
class ValidationDataset {
  /// Creates an immutable [ValidationDataset].
  const ValidationDataset({
    required this.schemaVersion,
    required this.sampleId,
    required this.birthInput,
    required this.expectedResult,
  });

  /// Dataset schema version.
  final String schemaVersion;

  /// Unique sample id.
  final String sampleId;

  /// Birth input payload from dataset.
  final Map<String, Object?> birthInput;

  /// Expected horoscope result payload from dataset.
  final Map<String, Object?> expectedResult;
}

