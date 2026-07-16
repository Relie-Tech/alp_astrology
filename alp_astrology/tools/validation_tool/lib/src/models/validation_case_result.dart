/// Per-sample validation comparison result.
class ValidationCaseResult {
  /// Creates an immutable [ValidationCaseResult].
  const ValidationCaseResult({
    required this.sampleId,
    required this.passed,
    this.differenceMessages = const <String>[],
    this.expectedSnapshot = const <String, Object?>{},
    this.actualSnapshot = const <String, Object?>{},
    this.errorMessage,
  });

  /// Dataset sample id.
  final String sampleId;

  /// Whether this sample passed validation.
  final bool passed;

  /// List of mismatch messages.
  final List<String> differenceMessages;

  /// Expected payload snapshot used during comparison.
  final Map<String, Object?> expectedSnapshot;

  /// Actual payload snapshot produced by engine adapter.
  final Map<String, Object?> actualSnapshot;

  /// Optional error message when execution failed.
  final String? errorMessage;
}

