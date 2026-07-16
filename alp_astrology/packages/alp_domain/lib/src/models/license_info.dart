/// License metadata for ALP feature access.
class LicenseInfo {
  /// Creates an immutable [LicenseInfo].
  const LicenseInfo({
    required this.licenseKey,
    required this.licensedTo,
    required this.issuedAt,
    required this.expiresAt,
    required this.isActive,
    this.planName,
  });

  /// Unique license key.
  final String licenseKey;

  /// Licensed user or organization name.
  final String licensedTo;

  /// License issue timestamp.
  final DateTime issuedAt;

  /// License expiry timestamp.
  final DateTime expiresAt;

  /// Current status of license.
  final bool isActive;

  /// Optional plan name.
  final String? planName;
}

