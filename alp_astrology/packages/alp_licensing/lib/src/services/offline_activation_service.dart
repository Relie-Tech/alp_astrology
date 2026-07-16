import '../contracts/device_fingerprint_provider.dart';
import '../contracts/license_validator.dart';
import '../models/activation_request.dart';
import '../models/activation_response.dart';
import '../models/license_record.dart';

/// Orchestrates offline activation flow for one-license-one-device policy.
///
/// Flow:
/// 1) Generate activation request
/// 2) Receive unlock code (activation response) from owner
/// 3) Validate unlock code against device fingerprint
/// 4) Build local license record for storage
class OfflineActivationService {
  /// Creates [OfflineActivationService].
  const OfflineActivationService({
    required this.deviceFingerprintProvider,
    required this.licenseValidator,
  });

  /// Device fingerprint provider dependency.
  final DeviceFingerprintProvider deviceFingerprintProvider;

  /// License validator dependency.
  final LicenseValidator licenseValidator;

  /// Creates an activation request for current device.
  Future<ActivationRequest> createActivationRequest({
    required String requestId,
    required String appId,
    required DateTime requestedAt,
    String? customerName,
    String? customerEmail,
    String? appVersion,
  }) async {
    final fingerprint = await deviceFingerprintProvider.getDeviceFingerprint();
    return ActivationRequest(
      requestId: requestId,
      appId: appId,
      deviceFingerprint: fingerprint,
      requestedAt: requestedAt,
      customerName: customerName,
      customerEmail: customerEmail,
      appVersion: appVersion,
    );
  }

  /// Validates activation response and builds local license record.
  ///
  /// This method performs no encryption operations by design.
  Future<LicenseRecord> activateOffline({
    required String licenseId,
    required ActivationResponse response,
    required DateTime activatedAt,
  }) async {
    final fingerprint = await deviceFingerprintProvider.getDeviceFingerprint();
    final isValid = await licenseValidator.validateActivationResponse(
      response: response,
      deviceFingerprint: fingerprint,
    );
    if (!isValid) {
      throw StateError('Invalid unlock code for this device.');
    }

    return LicenseRecord(
      licenseId: licenseId,
      deviceFingerprint: fingerprint,
      unlockCode: response.unlockCode,
      activatedAt: activatedAt,
      expiresAt: response.expiresAt,
      planName: response.planName,
      isActive: true,
    );
  }
}

