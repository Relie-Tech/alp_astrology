import 'package:alp_domain/alp_domain.dart';

/// Validates license state before restricted calculations.
abstract class LicenseValidator {
  /// Validates the provided [LicenseInfo].
  ///
  /// Throws domain-specific exceptions when license is invalid.
  void validateLicense(LicenseInfo? licenseInfo);
}

