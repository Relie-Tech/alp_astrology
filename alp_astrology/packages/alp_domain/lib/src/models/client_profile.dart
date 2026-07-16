import 'birth_details.dart';
import 'license_info.dart';

/// Core client profile model stored in ALP systems.
class ClientProfile {
  /// Creates an immutable [ClientProfile].
  const ClientProfile({
    required this.id,
    required this.fullName,
    required this.birthDetails,
    this.phoneNumber,
    this.email,
    this.notes,
    this.licenseInfo,
    this.createdAt,
    this.updatedAt,
  });

  /// Unique client identifier.
  final String id;

  /// Client full name.
  final String fullName;

  /// Birth details used for astrology engines.
  final BirthDetails birthDetails;

  /// Optional phone number.
  final String? phoneNumber;

  /// Optional email address.
  final String? email;

  /// Optional notes about the client.
  final String? notes;

  /// Optional license metadata associated with the profile.
  final LicenseInfo? licenseInfo;

  /// Optional created timestamp.
  final DateTime? createdAt;

  /// Optional last updated timestamp.
  final DateTime? updatedAt;
}

