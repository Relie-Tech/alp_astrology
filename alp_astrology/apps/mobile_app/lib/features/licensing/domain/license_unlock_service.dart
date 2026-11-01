import 'package:flutter/foundation.dart';
import 'package:alp_licensing/alp_licensing.dart';

import '../data/local_license_store.dart';
import 'license_device_binding_service.dart';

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

/// Verifies unlock codes and persists active licenses locally,
/// enforcing the 1-device policy via [LicenseDeviceBindingService].
class LicenseUnlockService {
  LicenseUnlockService(
    this._store, {
    LicenseDeviceBindingService? deviceBindingService,
  }) : _deviceBindingService =
            deviceBindingService ?? LicenseDeviceBindingService();

  final LocalLicenseStore _store;
  final LicenseDeviceBindingService _deviceBindingService;

  static Future<LicenseUnlockService> open({
    LicenseDeviceBindingService? deviceBindingService,
  }) async {
    final store = await LocalLicenseStore.open();
    return LicenseUnlockService(
      store,
      deviceBindingService: deviceBindingService,
    );
  }

  Future<LicenseUnlockResult> activateUnlockCode({
    required String unlockCode,
    String? expectedEmail,
    bool skipDeviceBinding = false,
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
          'Unlock code does not match the entered email address.',
        );
      }

      debugPrint('[LicenseUnlockService] Retrieving device fingerprint...');
      final fingerprint = await _store.deviceFingerprint();
      debugPrint('[LicenseUnlockService] Device fingerprint: $fingerprint');

      // 1-Device Cloud Binding Check
      if (!skipDeviceBinding) {
        final bindResult = await _deviceBindingService.registerOrVerifyDevice(
          email: token.email,
          deviceId: fingerprint,
          planName: token.productCode,
          expiresAt: token.expiresAt,
        );

        if (bindResult is DeviceBindingConflict) {
          debugPrint('[LicenseUnlockService] Device binding conflict! Registered to another device.');
          return LicenseUnlockFailure(
            'இந்த கணக்கு ஏற்கெனவே மற்றொரு சாதனத்தில் பயன்பாட்டில் உள்ளது. சாதனத்தை மாற்ற Admin-ஐத் தொடர்பு கொள்ளவும்.',
          );
        }

        if (bindResult is DeviceBindingNetworkRequired) {
          debugPrint('[LicenseUnlockService] Device binding network required.');
          return LicenseUnlockFailure(
            'சாதனத்தை பதிவு செய்ய ஒருமுறை இணைய இணைப்பு (Internet) தேவை. இணைப்பைச் சரிபார்க்கவும்.',
          );
        }

        if (bindResult is DeviceBindingFailure) {
          debugPrint('[LicenseUnlockService] Device binding failure: ${bindResult.message}');
          return LicenseUnlockFailure(
            'சாதன சரிபார்ப்பு தோல்வி: ${bindResult.message}',
          );
        }
      }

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

  /// Background verification: returns `false` if this device was unlinked or transferred to another device.
  Future<bool> verifyDeviceBindingInBackground(LicenseRecord record) async {
    try {
      final email = record.licenseId.split(':').last;
      final fingerprint = await _store.deviceFingerprint();
      final isValid = await _deviceBindingService.isDeviceActive(
        email: email,
        deviceId: fingerprint,
      );
      if (!isValid) {
        debugPrint(
          '[LicenseUnlockService] License transferred to another device. Revoking local activation.',
        );
        await _store.clear();
        return false;
      }
      return true;
    } catch (_) {
      return true;
    }
  }

  /// Deactivates this device so the user can transfer their license to another phone.
  Future<bool> deactivateCurrentDevice() async {
    final record = _store.readStoredRecord();
    if (record == null) return true;
    final email = record.licenseId.split(':').last;
    final fingerprint = await _store.deviceFingerprint();
    final success = await _deviceBindingService.deactivateDevice(
      email: email,
      deviceId: fingerprint,
    );
    await _store.clear();
    return success;
  }

  Future<void> clearLicense() => _store.clear();
}
