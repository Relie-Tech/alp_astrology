import 'validation_case_result.dart';

/// Aggregate summary for a validation run.
class ValidationSummary {
  /// Creates an immutable [ValidationSummary].
  const ValidationSummary({
    required this.runId,
    required this.totalCases,
    required this.passedCases,
    required this.failedCases,
    required this.startedAt,
    required this.completedAt,
    this.caseResults = const <ValidationCaseResult>[],
  });

  /// Validation run identifier.
  final String runId;

  /// Total dataset samples executed.
  final int totalCases;

  /// Number of passed samples.
  final int passedCases;

  /// Number of failed samples.
  final int failedCases;

  /// Validation run start time.
  final DateTime startedAt;

  /// Validation run completion time.
  final DateTime completedAt;

  /// All case-level outcomes.
  final List<ValidationCaseResult> caseResults;
}

