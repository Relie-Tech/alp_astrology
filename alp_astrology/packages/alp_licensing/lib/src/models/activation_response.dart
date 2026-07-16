/// Offline activation response payload returned by license owner/admin.
class ActivationResponse {
  /// Creates an immutable [ActivationResponse].
  const ActivationResponse({
    required this.requestId,
    required this.unlockCode,
    required this.issuedAt,
    required this.expiresAt,
    required this.planName,
    required this.isSingleDevice,
    this.notes,
  });

  /// Request identifier this response belongs to.
  final String requestId;

  /// Unlock code entered in app for offline activation.
  final String unlockCode;

  /// Unlock code issue timestamp.
  final DateTime issuedAt;

  /// Unlock code or license expiry timestamp.
  final DateTime expiresAt;

  /// License plan label.
  final String planName;

  /// Indicates one-license-per-device binding policy.
  final bool isSingleDevice;

  /// Optional remarks.
  final String? notes;
}

