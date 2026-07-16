import '../models/validation_case_result.dart';
import '../models/validation_dataset.dart';

/// Contract to compare expected and actual payloads.
abstract class ResultComparator {
  /// Compares expected vs actual and returns case-level result.
  ValidationCaseResult compare({
    required ValidationDataset dataset,
    required Map<String, Object?> actualResult,
  });
}

