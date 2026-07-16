import '../contracts/result_comparator.dart';
import '../models/validation_case_result.dart';
import '../models/validation_dataset.dart';

/// Placeholder comparator architecture for expected vs actual payloads.
class DeepResultComparator implements ResultComparator {
  /// Creates [DeepResultComparator].
  const DeepResultComparator({
    this.ignoredPaths = const <String>[],
  });

  /// Optional list of json paths ignored in comparison.
  final List<String> ignoredPaths;

  @override
  ValidationCaseResult compare({
    required ValidationDataset dataset,
    required Map<String, Object?> actualResult,
  }) {
    throw UnimplementedError(
      'Comparison algorithm is not implemented yet.',
    );
  }
}

