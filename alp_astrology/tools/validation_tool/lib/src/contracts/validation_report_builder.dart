import '../models/validation_case_result.dart';
import '../models/validation_summary.dart';

/// Contract to build aggregate pass/fail summary.
abstract class ValidationReportBuilder {
  /// Builds a [ValidationSummary] from all case results.
  ValidationSummary build({
    required String runId,
    required DateTime startedAt,
    required DateTime completedAt,
    required List<ValidationCaseResult> caseResults,
  });
}

