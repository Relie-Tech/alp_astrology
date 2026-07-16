/// Domain repository abstraction for reports feature.
abstract class ReportsRepository {
  /// Stores report metadata.
  Future<void> saveReport();

  /// Returns reports for a specific client.
  Future<List<Object>> getReportsByClient(String clientId);
}

