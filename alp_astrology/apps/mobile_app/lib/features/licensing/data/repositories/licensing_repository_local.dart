import '../../domain/licensing_repository.dart';
import '../datasources/license_local_datasource.dart';

/// Local Isar-backed repository architecture for licensing.
class LicensingRepositoryLocal implements LicensingRepository {
  /// Creates [LicensingRepositoryLocal].
  const LicensingRepositoryLocal(this.localDataSource);

  /// Local datasource dependency.
  final LicenseLocalDataSource localDataSource;

  @override
  Future<void> saveLicense() {
    throw UnimplementedError('Map license model and persist locally.');
  }

  @override
  Future<Object?> getActiveLicense() {
    throw UnimplementedError('Read active license from local datasource.');
  }

  @override
  Future<void> clearLicense() {
    throw UnimplementedError('Clear local license records.');
  }
}

