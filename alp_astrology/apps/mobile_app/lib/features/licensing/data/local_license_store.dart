import 'dart:convert';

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

  Future<String> deviceFingerprint() async {
    final existing = _prefs.getString(_deviceFingerprintKey);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }

    final generated = _generateFingerprint();
    await _prefs.setString(_deviceFingerprintKey, generated);
    return generated;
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
