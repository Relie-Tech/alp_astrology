/// Offline activation request payload generated on client device.
class ActivationRequest {
  /// Creates an immutable [ActivationRequest].
  const ActivationRequest({
    required this.requestId,
    required this.appId,
    required this.deviceFingerprint,
    required this.requestedAt,
    this.customerName,
    this.customerEmail,
    this.appVersion,
  });

  /// Unique request identifier.
  final String requestId;

  /// Application identifier.
  final String appId;

  /// Device fingerprint generated locally.
  final String deviceFingerprint;

  /// Request creation timestamp.
  final DateTime requestedAt;

  /// Optional customer display name.
  final String? customerName;

  /// Optional customer email.
  final String? customerEmail;

  /// Optional app version.
  final String? appVersion;
}

