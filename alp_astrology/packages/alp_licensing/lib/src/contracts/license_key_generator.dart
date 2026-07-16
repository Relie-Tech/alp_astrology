import '../models/activation_request.dart';
import '../models/activation_response.dart';

/// Contract for generating unlock codes from activation requests.
///
/// Note: Encryption/signing implementation is intentionally excluded here.
abstract class LicenseKeyGenerator {
  /// Generates an [ActivationResponse] for a given activation request.
  Future<ActivationResponse> generateUnlockCode(
    ActivationRequest request,
  );
}

