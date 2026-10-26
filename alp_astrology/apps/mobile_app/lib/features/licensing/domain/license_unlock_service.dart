import 'package:flutter/foundation.dart';
import 'package:alp_licensing/alp_licensing.dart';

import '../data/local_license_store.dart';

/// Result of attempting to activate a pasted unlock code.
sealed class LicenseUnlockResult {}

class LicenseUnlockSuccess extends LicenseUnlockResult {
  LicenseUnlockSuccess(this.record);

  final LicenseRecord record;
}

class LicenseUnlockFailure extends LicenseUnlockResult {
  LicenseUnlockFailure(this.message);

  final String message;
}

/// Verifies unlock codes and persists active licenses locally.
class LicenseUnlockService {
  LicenseUnlockService(this._store);

  final LocalLicenseStore _store;

  static Future<LicenseUnlockService> open() async {
    final store = await LocalLicenseStore.open();
    return LicenseUnlockService(store);
  }

  Future<LicenseUnlockResult> activateUnlockCode({
    required String unlockCode,
    String? expectedEmail,
  }) async {
    try {
      debugPrint('[LicenseUnlockService] Starting unlock code activation...');
      final token = await SignedUnlockCodec.verifyUnlockCode(unlockCode);
      debugPrint('[LicenseUnlockService] Verified token for email: ${token.email}');

      if (expectedEmail != null &&
          expectedEmail.trim().isNotEmpty &&
          token.email != expectedEmail.trim().toLowerCase()) {
        debugPrint(
          '[LicenseUnlockService] Email mismatch. Expected: ${expectedEmail.trim().toLowerCase()}, Token email: ${token.email}',
        );
        return LicenseUnlockFailure(
          'Unlock code does not match the email on this device.',
        );
      }

      debugPrint('[LicenseUnlockService] Retrieving device fingerprint...');
      final fingerprint = await _store.deviceFingerprint();
      debugPrint('[LicenseUnlockService] Device fingerprint: $fingerprint');

      final activatedAt = DateTime.now().toUtc();
      final record = LicenseRecord(
        licenseId: '${token.productCode}:${token.email}',
        deviceFingerprint: fingerprint,
        unlockCode: unlockCode.trim(),
        activatedAt: activatedAt,
        expiresAt: token.expiresAt,
        planName: token.productCode,
        isActive: true,
        subscriptionStartsAt: token.subscriptionStartsAt,
      );

      debugPrint('[LicenseUnlockService] Saving license record to store...');
      await _store.saveRecord(record);
      debugPrint('[LicenseUnlockService] License record saved successfully!');
      return LicenseUnlockSuccess(record);
    } on FormatException catch (error) {
      debugPrint('[LicenseUnlockService] FormatException: ${error.message}');
      return LicenseUnlockFailure(error.message);
    } catch (error, stackTrace) {
      debugPrint('[LicenseUnlockService] Unexpected Error: $error\n$stackTrace');
      return LicenseUnlockFailure('Unlock failed due to error: $error');
    }
  }

  Future<LicenseRecord?> loadActiveRecord({DateTime? now}) async {
    final stored = _store.readStoredRecord(now: now, requireActive: true);
    if (stored == null) {
      return null;
    }

    try {
      final token = await SignedUnlockCodec.verifyUnlockCode(
        stored.unlockCode,
        now: now,
      );
      final fingerprint = await _store.deviceFingerprint();
      if (stored.deviceFingerprint != fingerprint) {
        await _store.clear();
        return null;
      }

      return LicenseRecord(
        licenseId: '${token.productCode}:${token.email}',
        deviceFingerprint: fingerprint,
        unlockCode: stored.unlockCode.trim(),
        activatedAt: stored.activatedAt,
        expiresAt: token.expiresAt,
        planName: token.productCode,
        isActive: true,
        subscriptionStartsAt: token.subscriptionStartsAt,
      );
    } on FormatException {
      await _store.clear();
      return null;
    }
  }

  Future<void> clearLicense() => _store.clear();
}
