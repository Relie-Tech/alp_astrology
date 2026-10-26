import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminLicenseHistoryEntry {
  const AdminLicenseHistoryEntry({
    required this.email,
    required this.productCode,
    required this.requestKey,
    required this.subscriptionStartsAt,
    required this.expiresAt,
    required this.savedAt,
  });

  final String email;
  final String productCode;
  final String requestKey;
  final DateTime subscriptionStartsAt;
  final DateTime expiresAt;
  final DateTime savedAt;

  String get lookupKey => '$productCode:$email';

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'productCode': productCode,
      'requestKey': requestKey,
      'subscriptionStartsAt': subscriptionStartsAt.toUtc().toIso8601String(),
      'expiresAt': expiresAt.toUtc().toIso8601String(),
      'savedAt': savedAt.toUtc().toIso8601String(),
    };
  }

  factory AdminLicenseHistoryEntry.fromJson(Map<String, dynamic> json) {
    return AdminLicenseHistoryEntry(
      email: '${json['email']}',
      productCode: '${json['productCode']}',
      requestKey: '${json['requestKey']}',
      subscriptionStartsAt:
          DateTime.parse('${json['subscriptionStartsAt']}').toUtc(),
      expiresAt: DateTime.parse('${json['expiresAt']}').toUtc(),
      savedAt: DateTime.parse('${json['savedAt']}').toUtc(),
    );
  }
}

class AdminLicenseHistoryStore {
  AdminLicenseHistoryStore(this._prefs);

  static const _storageKey = 'admin_license_history';

  final SharedPreferences? _prefs;
  final List<AdminLicenseHistoryEntry> _inMemoryFallback = [];

  static Future<AdminLicenseHistoryStore> open() async {
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 1),
      );
      return AdminLicenseHistoryStore(prefs);
    } catch (e) {
      debugPrint('AdminLicenseHistoryStore SharedPreferences fallback: $e');
      return AdminLicenseHistoryStore(null);
    }
  }

  Future<void> save(AdminLicenseHistoryEntry entry) async {
    try {
      final records = _readAll();
      records.removeWhere((item) => item.lookupKey == entry.lookupKey);
      records.insert(0, entry);

      final trimmed = records.take(200).map((item) => item.toJson()).toList();
      _inMemoryFallback.clear();
      _inMemoryFallback.addAll(records.take(200));

      final prefs = _prefs;
      if (prefs != null) {
        await prefs.setString(_storageKey, jsonEncode(trimmed)).timeout(
          const Duration(seconds: 1),
        );
      }
    } catch (e) {
      debugPrint('AdminLicenseHistoryStore.save fallback: $e');
    }
  }

  AdminLicenseHistoryEntry? findByRequestKey(String requestKey) {
    final normalized = requestKey.trim();
    for (final entry in _readAll()) {
      if (entry.requestKey == normalized) {
        return entry;
      }
    }
    return null;
  }

  AdminLicenseHistoryEntry? findByEmailAndProduct({
    required String email,
    required String productCode,
  }) {
    final lookup = '$productCode:${email.trim().toLowerCase()}';
    for (final entry in _readAll()) {
      if (entry.lookupKey == lookup) {
        return entry;
      }
    }
    return null;
  }

  List<AdminLicenseHistoryEntry> get allEntries => _readAll();

  List<AdminLicenseHistoryEntry> _readAll() {
    try {
      final prefs = _prefs;
      if (prefs == null) {
        return List<AdminLicenseHistoryEntry>.from(_inMemoryFallback);
      }
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) {
        return List<AdminLicenseHistoryEntry>.from(_inMemoryFallback);
      }

      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) {
        return List<AdminLicenseHistoryEntry>.from(_inMemoryFallback);
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(AdminLicenseHistoryEntry.fromJson)
          .toList();
    } catch (e) {
      return List<AdminLicenseHistoryEntry>.from(_inMemoryFallback);
    }
  }
}
