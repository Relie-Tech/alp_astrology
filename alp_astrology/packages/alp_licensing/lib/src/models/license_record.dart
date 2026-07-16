/// Local persisted license record after successful offline activation.
class LicenseRecord {
  /// Creates an immutable [LicenseRecord].
  const LicenseRecord({
    required this.licenseId,
    required this.deviceFingerprint,
    required this.unlockCode,
    required this.activatedAt,
    required this.expiresAt,
    required this.planName,
    required this.isActive,
    this.subscriptionStartsAt,
  });

  /// Local license identifier.
  final String licenseId;

  /// Device fingerprint bound to this license.
  final String deviceFingerprint;

  /// Unlock code used for activation.
  final String unlockCode;

  /// Activation timestamp.
  final DateTime activatedAt;

  /// License expiry timestamp.
  final DateTime expiresAt;

  /// Plan label.
  final String planName;

  /// Original subscription start date from the unlock token.
  final DateTime? subscriptionStartsAt;

  /// Current local activation state.
  final bool isActive;
}

