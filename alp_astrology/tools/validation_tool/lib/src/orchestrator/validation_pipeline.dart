import '../contracts/contracts.dart';
import '../models/models.dart';

/// End-to-end validation orchestrator.
///
/// Pipeline:
/// 1) Load datasets
/// 2) Run engine for each sample
/// 3) Compare expected vs actual
/// 4) Build pass/fail summary
/// 5) Export summary artifact
class ValidationPipeline {
  /// Creates [ValidationPipeline].
  const ValidationPipeline({
    required this.datasetLoader,
    required this.engineRunner,
    required this.resultComparator,
    required this.reportBuilder,
    required this.summaryExporter,
  });

  /// Dataset loader.
  final DatasetLoader datasetLoader;

  /// Engine runner adapter.
  final EngineRunner engineRunner;

  /// Comparator for expected vs actual payloads.
  final ResultComparator resultComparator;

  /// Pass/fail report builder.
  final ValidationReportBuilder reportBuilder;

  /// Summary exporter.
  final SummaryExporter summaryExporter;

  /// Runs validation and returns final summary.
  Future<ValidationSummary> run({
    required String runId,
  }) async {
    final startedAt = DateTime.now();
    final datasets = await datasetLoader.loadDatasets();
    final caseResults = <ValidationCaseResult>[];

    for (final dataset in datasets) {
      try {
        final actual = await engineRunner.run(dataset);
        final result = resultComparator.compare(
          dataset: dataset,
          actualResult: actual,
        );
        caseResults.add(result);
      } catch (error) {
        caseResults.add(
          ValidationCaseResult(
            sampleId: dataset.sampleId,
            passed: false,
            errorMessage: error.toString(),
            expectedSnapshot: dataset.expectedResult,
          ),
        );
      }
    }

    final completedAt = DateTime.now();
    final summary = reportBuilder.build(
      runId: runId,
      startedAt: startedAt,
      completedAt: completedAt,
      caseResults: caseResults,
    );
    await summaryExporter.export(summary);
    return summary;
  }
}

