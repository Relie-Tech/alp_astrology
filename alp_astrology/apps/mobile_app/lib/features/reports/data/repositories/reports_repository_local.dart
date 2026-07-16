import '../../domain/reports_repository.dart';
import '../datasources/report_local_datasource.dart';

/// Local Isar-backed repository architecture for reports.
class ReportsRepositoryLocal implements ReportsRepository {
  /// Creates [ReportsRepositoryLocal].
  const ReportsRepositoryLocal(this.localDataSource);

  /// Local datasource dependency.
  final ReportLocalDataSource localDataSource;

  @override
  Future<void> saveReport() {
    throw UnimplementedError('Map report model and persist locally.');
  }

  @override
  Future<List<Object>> getReportsByClient(String clientId) {
    throw UnimplementedError('Load reports from local datasource.');
  }
}

