import '../models/validation_summary.dart';

/// Contract to export validation summary in any supported format.
abstract class SummaryExporter {
  /// Exports [summary] and returns output artifact path.
  Future<String> export(ValidationSummary summary);
}

