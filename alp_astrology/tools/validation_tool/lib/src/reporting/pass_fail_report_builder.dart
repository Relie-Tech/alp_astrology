import '../contracts/validation_report_builder.dart';
import '../models/validation_case_result.dart';
import '../models/validation_summary.dart';

/// Builds pass/fail summary from case-level outcomes.
class PassFailReportBuilder implements ValidationReportBuilder {
  /// Creates [PassFailReportBuilder].
  const PassFailReportBuilder();

  @override
  ValidationSummary build({
    required String runId,
    required DateTime startedAt,
    required DateTime completedAt,
    required List<ValidationCaseResult> caseResults,
  }) {
    final passedCases = caseResults.where((r) => r.passed).length;
    final failedCases = caseResults.length - passedCases;

    return ValidationSummary(
      runId: runId,
      totalCases: caseResults.length,
      passedCases: passedCases,
      failedCases: failedCases,
      startedAt: startedAt,
      completedAt: completedAt,
      caseResults: caseResults,
    );
  }
}

