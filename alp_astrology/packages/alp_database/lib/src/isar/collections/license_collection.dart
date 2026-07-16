import 'package:isar/isar.dart';

part 'license_collection.g.dart';

/// Local Isar collection for offline license state.
@collection
class LicenseCollection {
  /// Isar auto-increment id.
  Id id = Isar.autoIncrement;

  /// External license identifier.
  late String licenseId;

  /// License key or token reference.
  late String licenseKey;

  /// Plan label.
  late String planName;

  /// Device fingerprint bound to license.
  late String deviceFingerprint;

  /// License issue timestamp.
  late DateTime issuedAt;

  /// License expiry timestamp.
  late DateTime expiresAt;

  /// Current status.
  late String status;

  /// Last local validation timestamp.
  DateTime? lastValidatedAt;
}
