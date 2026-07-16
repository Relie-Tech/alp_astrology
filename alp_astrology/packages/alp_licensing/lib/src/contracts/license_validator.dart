import '../models/activation_response.dart';
import '../models/license_record.dart';

/// Contract for validating offline license data against device context.
abstract class LicenseValidator {
  /// Validates entered unlock response for the provided device fingerprint.
  Future<bool> validateActivationResponse({
    required ActivationResponse response,
    required String deviceFingerprint,
  });

  /// Validates persisted local license record.
  Future<bool> validateLocalLicense({
    required LicenseRecord licenseRecord,
    required String deviceFingerprint,
    required DateTime now,
  });
}

