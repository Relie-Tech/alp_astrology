import 'package:alp_database/alp_database.dart';

/// Local datasource contract for report metadata persistence.
abstract class ReportLocalDataSource {
  /// Saves report metadata.
  Future<void> saveReport(ReportCollection report);

  /// Gets all reports for a client.
  Future<List<ReportCollection>> getByClientId(String clientId);

  /// Gets report by external id.
  Future<ReportCollection?> getByReportId(String reportId);
}

