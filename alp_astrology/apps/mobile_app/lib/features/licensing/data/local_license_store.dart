import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alp_licensing/alp_licensing.dart';

const _licenseRecordKey = 'app_license_record';
const _deviceFingerprintKey = 'app_device_fingerprint';

/// Persists and loads the local [LicenseRecord].
class LocalLicenseStore {
  LocalLicenseStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalLicenseStore> open() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalLicenseStore(prefs);
  }

  LicenseRecord? readActiveRecord({DateTime? now}) {
    return readStoredRecord(now: now, requireActive: true);
  }

  /// Reads persisted license JSON without signature verification.
  LicenseRecord? readStoredRecord({
    DateTime? now,
    bool requireActive = false,
  }) {
    final raw = _prefs.getString(_licenseRecordKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    final json = jsonDecode(raw);
    if (json is! Map<String, dynamic>) {
      return null;
    }

    final record = _recordFromJson(json);
    final clock = now ?? DateTime.now().toUtc();
    if (!record.expiresAt.isAfter(clock)) {
      return null;
    }
    if (requireActive && !record.isActive) {
      return null;
    }
    return record;
  }

  Future<void> saveRecord(LicenseRecord record) async {
    await _prefs.setString(_licenseRecordKey, jsonEncode(_recordToJson(record)));
    await _prefs.setBool('app_paid_unlocked', record.isActive);
  }

  Future<void> clear() async {
    await _prefs.remove(_licenseRecordKey);
    await _prefs.setBool('app_paid_unlocked', false);
  }

  /// Retrieves a stable, persistent hardware-bound device fingerprint.
  /// Survives app uninstallation & reinstallation on the same physical phone.
  Future<String> deviceFingerprint() async {
    final existing = _prefs.getString(_deviceFingerprintKey);
    if (existing != null && existing.isNotEmpty && existing.startsWith('hw_')) {
      return existing;
    }

    String? hardwareId;
    try {
      final deviceInfo = DeviceInfoPlugin();
      if (kIsWeb) {
        final webInfo = await deviceInfo.webBrowserInfo;
        hardwareId = 'hw_web_${webInfo.browserName.name}_${webInfo.userAgent.hashCode.abs()}';
      } else if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        final rawId = androidInfo.id.trim();
        if (rawId.isNotEmpty) {
          hardwareId = 'hw_and_$rawId';
        }
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        final rawId = iosInfo.identifierForVendor?.trim();
        if (rawId != null && rawId.isNotEmpty) {
          hardwareId = 'hw_ios_$rawId';
        }
      } else if (Platform.isWindows) {
        final winInfo = await deviceInfo.windowsInfo;
        final rawId = winInfo.deviceId.trim();
        if (rawId.isNotEmpty) {
          hardwareId = 'hw_win_$rawId';
        }
      } else if (Platform.isMacOS) {
        final macInfo = await deviceInfo.macOsInfo;
        final rawId = macInfo.systemGUID?.trim();
        if (rawId != null && rawId.isNotEmpty) {
          hardwareId = 'hw_mac_$rawId';
        }
      } else if (Platform.isLinux) {
        final linuxInfo = await deviceInfo.linuxInfo;
        final rawId = linuxInfo.machineId?.trim();
        if (rawId != null && rawId.isNotEmpty) {
          hardwareId = 'hw_lnx_$rawId';
        }
      }
    } catch (e) {
      debugPrint('[LocalLicenseStore] Hardware info retrieval fallback: $e');
    }

    final resolved = (hardwareId != null && hardwareId.isNotEmpty)
        ? hardwareId
        : (existing != null && existing.isNotEmpty
            ? existing
            : _generateFingerprint());

    await _prefs.setString(_deviceFingerprintKey, resolved);
    return resolved;
  }

  String _generateFingerprint() {
    final stamp = DateTime.now().toUtc().microsecondsSinceEpoch;
    return 'alp-$stamp-${stamp % 100000}';
  }

  static Map<String, dynamic> _recordToJson(LicenseRecord record) {
    return {
      'licenseId': record.licenseId,
      'deviceFingerprint': record.deviceFingerprint,
      'unlockCode': record.unlockCode,
      'activatedAt': record.activatedAt.toUtc().toIso8601String(),
      'expiresAt': record.expiresAt.toUtc().toIso8601String(),
      'planName': record.planName,
      'isActive': record.isActive,
      if (record.subscriptionStartsAt != null)
        'subscriptionStartsAt':
            record.subscriptionStartsAt!.toUtc().toIso8601String(),
    };
  }

  static LicenseRecord _recordFromJson(Map<String, dynamic> json) {
    return LicenseRecord(
      licenseId: '${json['licenseId']}',
      deviceFingerprint: '${json['deviceFingerprint']}',
      unlockCode: '${json['unlockCode']}',
      activatedAt: DateTime.parse('${json['activatedAt']}').toUtc(),
      expiresAt: DateTime.parse('${json['expiresAt']}').toUtc(),
      planName: '${json['planName']}',
      isActive: json['isActive'] == true,
      subscriptionStartsAt: json['subscriptionStartsAt'] == null
          ? null
          : DateTime.parse('${json['subscriptionStartsAt']}').toUtc(),
    );
  }
}
