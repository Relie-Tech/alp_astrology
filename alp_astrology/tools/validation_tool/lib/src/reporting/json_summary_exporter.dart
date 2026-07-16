import '../contracts/summary_exporter.dart';
import '../models/validation_summary.dart';

/// Placeholder exporter architecture for validation summary json.
class JsonSummaryExporter implements SummaryExporter {
  /// Creates [JsonSummaryExporter].
  const JsonSummaryExporter({required this.outputDirectoryPath});

  /// Destination directory for summary artifacts.
  final String outputDirectoryPath;

  @override
  Future<String> export(ValidationSummary summary) {
    throw UnimplementedError(
      'Summary export IO implementation is not added yet.',
    );
  }
}

