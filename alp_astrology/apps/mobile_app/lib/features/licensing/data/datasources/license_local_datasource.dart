import 'package:alp_database/alp_database.dart';

/// Local datasource contract for license persistence.
abstract class LicenseLocalDataSource {
  /// Saves or updates local license record.
  Future<void> saveLicense(LicenseCollection license);

  /// Returns currently active license, if any.
  Future<LicenseCollection?> getActiveLicense();

  /// Clears all license records.
  Future<void> clearLicenses();
}

