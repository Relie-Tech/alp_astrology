/// ALP module output model.
class AlpResult {
  /// Creates an immutable [AlpResult].
  const AlpResult({
    required this.score,
    required this.summary,
    this.tags = const <String>[],
    this.generatedAt,
  });

  /// Numeric ALP score.
  final double score;

  /// Human-readable ALP summary.
  final String summary;

  /// Optional labels associated with the result.
  final List<String> tags;

  /// Optional timestamp when this result was generated.
  final DateTime? generatedAt;
}

