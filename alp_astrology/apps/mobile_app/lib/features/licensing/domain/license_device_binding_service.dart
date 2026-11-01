import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

sealed class DeviceBindingResult {
  const DeviceBindingResult();
}

class DeviceBindingSuccess extends DeviceBindingResult {
  const DeviceBindingSuccess({
    required this.deviceId,
    this.isExistingDevice = false,
  });

  final String deviceId;
  final bool isExistingDevice;
}

class DeviceBindingConflict extends DeviceBindingResult {
  const DeviceBindingConflict({
    required this.registeredDeviceId,
    this.registeredAt,
    this.registeredDeviceModel,
  });

  final String registeredDeviceId;
  final DateTime? registeredAt;
  final String? registeredDeviceModel;

  String localizedMessage({required bool isEnglish}) {
    if (isEnglish) {
      return 'This license is already active on another device. Please contact Admin to switch devices.';
    }
    return 'இந்த கணக்கு ஏற்கெனவே மற்றொரு சாதனத்தில் பயன்பாட்டில் உள்ளது. சாதனத்தை மாற்ற Admin-ஐத் தொடர்பு கொள்ளவும்.';
  }
}

class DeviceBindingNetworkRequired extends DeviceBindingResult {
  const DeviceBindingNetworkRequired([this.customMessage]);

  final String? customMessage;

  String localizedMessage({required bool isEnglish}) {
    if (customMessage != null && customMessage!.isNotEmpty) {
      return customMessage!;
    }
    if (isEnglish) {
      return 'Internet connection is required once to verify and register your device.';
    }
    return 'சாதனத்தை பதிவு செய்ய ஒருமுறை இணைய இணைப்பு (Internet) தேவை. இணைப்பைச் சரிபார்க்கவும்.';
  }
}

class DeviceBindingFailure extends DeviceBindingResult {
  const DeviceBindingFailure(this.message);

  final String message;
}

/// Enforces the 1-device policy per active license through Firebase Cloud.
class LicenseDeviceBindingService {
  LicenseDeviceBindingService({FirebaseFirestore? firestore})
      : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  FirebaseFirestore get firestore => _firestore ?? FirebaseFirestore.instance;

  static const String collectionName = 'license_devices';

  /// Registers or validates device binding during license unlock code entry.
  Future<DeviceBindingResult> registerOrVerifyDevice({
    required String email,
    required String deviceId,
    required String planName,
    required DateTime expiresAt,
    String? deviceInfo,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty) {
      return const DeviceBindingFailure('Email address is missing');
    }

    try {
      final docRef = firestore.collection(collectionName).doc(cleanEmail);

      // Atomic transaction prevents race conditions if activated simultaneously on 2 phones
      return await firestore.runTransaction<DeviceBindingResult>((tx) async {
        final snapshot = await tx.get(docRef);

        final model = deviceInfo ??
            (kIsWeb
                ? 'Web Browser'
                : '${defaultTargetPlatform.name} Device');

        if (!snapshot.exists) {
          // Brand new activation on first device!
          tx.set(docRef, {
            'email': cleanEmail,
            'activeDeviceId': deviceId,
            'deviceModel': model,
            'planName': planName,
            'registeredAt': FieldValue.serverTimestamp(),
            'lastActiveAt': FieldValue.serverTimestamp(),
            'expiresAt': expiresAt.toUtc().toIso8601String(),
          });
          return DeviceBindingSuccess(
            deviceId: deviceId,
            isExistingDevice: false,
          );
        }

        final data = snapshot.data() ?? {};
        final activeDeviceId = data['activeDeviceId'] as String?;

        // Case 1: Unassigned / Reset by Admin / Previously Deactivated / Legacy format migration
        final isLegacyFormat =
            activeDeviceId != null && activeDeviceId.startsWith('alp-');
        if (activeDeviceId == null ||
            activeDeviceId.isEmpty ||
            isLegacyFormat) {
          tx.update(docRef, {
            'activeDeviceId': deviceId,
            'deviceModel': model,
            'planName': planName,
            'registeredAt': FieldValue.serverTimestamp(),
            'lastActiveAt': FieldValue.serverTimestamp(),
            'expiresAt': expiresAt.toUtc().toIso8601String(),
          });
          return DeviceBindingSuccess(
            deviceId: deviceId,
            isExistingDevice: false,
          );
        }

        // Case 2: Same device renewing or re-activating!
        if (activeDeviceId == deviceId) {
          tx.update(docRef, {
            'deviceModel': model,
            'planName': planName,
            'lastActiveAt': FieldValue.serverTimestamp(),
            'expiresAt': expiresAt.toUtc().toIso8601String(),
          });
          return DeviceBindingSuccess(
            deviceId: deviceId,
            isExistingDevice: true,
          );
        }

        // Case 3: Different device - Block access!
        DateTime? regAt;
        final rawReg = data['registeredAt'];
        if (rawReg is Timestamp) {
          regAt = rawReg.toDate();
        }
        return DeviceBindingConflict(
          registeredDeviceId: activeDeviceId,
          registeredAt: regAt,
          registeredDeviceModel: data['deviceModel'] as String?,
        );
      }).timeout(const Duration(seconds: 12));
    } on FirebaseException catch (e) {
      debugPrint('[LicenseDeviceBindingService] FirebaseException: ${e.code} - ${e.message}');
      if (e.code == 'unavailable' ||
          e.code == 'network-request-failed' ||
          e.message?.contains('network') == true) {
        return const DeviceBindingNetworkRequired();
      }
      return DeviceBindingFailure(e.message ?? e.code);
    } catch (e) {
      debugPrint('[LicenseDeviceBindingService] Error: $e');
      final str = e.toString().toLowerCase();
      if (str.contains('network') || str.contains('socket') || str.contains('timeout')) {
        return const DeviceBindingNetworkRequired();
      }
      return DeviceBindingFailure(e.toString());
    }
  }

  /// Verifies if [deviceId] is still the active device registered for [email].
  /// Non-blocking for offline users: returns `true` if offline or on network failure.
  /// Returns `false` ONLY if online and another device is actively registered.
  Future<bool> isDeviceActive({
    required String email,
    required String deviceId,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty) return true;

    try {
      final doc = await firestore
          .collection(collectionName)
          .doc(cleanEmail)
          .get()
          .timeout(const Duration(seconds: 6));

      if (!doc.exists) return true;
      final active = doc.data()?['activeDeviceId'] as String?;
      if (active == null || active.isEmpty) return true;
      return active == deviceId;
    } catch (_) {
      // Don't interrupt offline astrologers when no connection
      return true;
    }
  }

  /// Deactivates this device so the user can transfer their license to another phone.
  Future<bool> deactivateDevice({
    required String email,
    required String deviceId,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty) return false;

    try {
      final docRef = firestore.collection(collectionName).doc(cleanEmail);
      final doc = await docRef.get().timeout(const Duration(seconds: 8));
      if (!doc.exists) return true;

      final active = doc.data()?['activeDeviceId'] as String?;
      if (active == deviceId ||
          (active != null && active.startsWith('alp-'))) {
        await docRef.update({
          'activeDeviceId': null,
          'deactivatedAt': FieldValue.serverTimestamp(),
          'deactivatedBy': deviceId,
        }).timeout(const Duration(seconds: 8));
      }
      return true;
    } catch (e) {
      debugPrint('[LicenseDeviceBindingService] deactivateDevice error: $e');
      return false;
    }
  }
}

