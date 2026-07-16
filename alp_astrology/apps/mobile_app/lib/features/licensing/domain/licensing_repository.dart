/// Domain repository abstraction for licensing feature.
abstract class LicensingRepository {
  /// Saves active license details.
  Future<void> saveLicense();

  /// Returns active license data.
  Future<Object?> getActiveLicense();

  /// Clears stored license data.
  Future<void> clearLicense();
}

