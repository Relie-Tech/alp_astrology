import 'package:alp_licensing/alp_licensing.dart';
import 'package:alp_mobile_app/features/licensing/data/local_license_store.dart';
import 'package:alp_mobile_app/features/licensing/domain/license_device_binding_service.dart';
import 'package:alp_mobile_app/features/licensing/domain/license_unlock_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// In-memory fake implementation of [LicenseDeviceBindingService] for QA tests.
class FakeLicenseDeviceBindingService implements LicenseDeviceBindingService {
  final Map<String, Map<String, dynamic>> _cloudStore = {};
  bool simulateNetworkError = false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<DeviceBindingResult> registerOrVerifyDevice({
    required String email,
    required String deviceId,
    required String planName,
    required DateTime expiresAt,
    String? deviceInfo,
  }) async {
    if (simulateNetworkError) {
      return const DeviceBindingNetworkRequired();
    }

    final cleanEmail = email.trim().toLowerCase();
    final existing = _cloudStore[cleanEmail];

    if (existing == null) {
      _cloudStore[cleanEmail] = {
        'activeDeviceId': deviceId,
        'planName': planName,
        'expiresAt': expiresAt.toIso8601String(),
        'deviceModel': deviceInfo ?? 'Test Device',
      };
      return DeviceBindingSuccess(deviceId: deviceId, isExistingDevice: false);
    }

    final activeId = existing['activeDeviceId'] as String?;
    if (activeId == null || activeId.isEmpty) {
      existing['activeDeviceId'] = deviceId;
      existing['planName'] = planName;
      existing['expiresAt'] = expiresAt.toIso8601String();
      return DeviceBindingSuccess(deviceId: deviceId, isExistingDevice: false);
    }

    if (activeId == deviceId) {
      existing['planName'] = planName;
      existing['expiresAt'] = expiresAt.toIso8601String();
      return DeviceBindingSuccess(deviceId: deviceId, isExistingDevice: true);
    }

    return DeviceBindingConflict(
      registeredDeviceId: activeId,
      registeredDeviceModel: existing['deviceModel'] as String?,
    );
  }

  @override
  Future<bool> isDeviceActive({
    required String email,
    required String deviceId,
  }) async {
    if (simulateNetworkError) return true; // offline fallback
    final cleanEmail = email.trim().toLowerCase();
    final existing = _cloudStore[cleanEmail];
    if (existing == null) return true;
    final active = existing['activeDeviceId'] as String?;
    if (active == null || active.isEmpty) return true;
    return active == deviceId;
  }

  @override
  Future<bool> deactivateDevice({
    required String email,
    required String deviceId,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final existing = _cloudStore[cleanEmail];
    if (existing != null && existing['activeDeviceId'] == deviceId) {
      existing['activeDeviceId'] = null;
    }
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('1-Device Policy & Device Binding Service QA Tests', () {
    const requestKey = '2.4.0::ADV7Day:astrologer@alp.com';
    final subscriptionStartsAt = DateTime.utc(2026, 10, 31, 12, 00);

    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Device 1 successfully registers and activates license', () async {
      final store = await LocalLicenseStore.open();
      final fakeBinding = FakeLicenseDeviceBindingService();
      final service = LicenseUnlockService(store, deviceBindingService: fakeBinding);

      final unlockCode = await SignedUnlockCodec.generateUnlockCode(
        request: LicenseRequest.parse(requestKey),
        subscriptionStartsAt: subscriptionStartsAt,
      );

      final result = await service.activateUnlockCode(
        unlockCode: unlockCode,
        expectedEmail: 'astrologer@alp.com',
      );

      expect(result, isA<LicenseUnlockSuccess>());
      final active = await service.loadActiveRecord();
      expect(active, isNotNull);
      expect(active!.planName, 'ADV7Day');
    });

    test('Device 2 is BLOCKED when attempting to use the same email license', () async {
      final fakeBinding = FakeLicenseDeviceBindingService();

      // Step 1: Device 1 activates
      final store1 = await LocalLicenseStore.open();
      final service1 = LicenseUnlockService(store1, deviceBindingService: fakeBinding);
      final unlockCode = await SignedUnlockCodec.generateUnlockCode(
        request: LicenseRequest.parse(requestKey),
        subscriptionStartsAt: subscriptionStartsAt,
      );
      final result1 = await service1.activateUnlockCode(
        unlockCode: unlockCode,
        expectedEmail: 'astrologer@alp.com',
      );
      expect(result1, isA<LicenseUnlockSuccess>());

      // Step 2: Device 2 has a different device fingerprint
      SharedPreferences.setMockInitialValues({
        'app_device_fingerprint': 'alp-phone-2-uuid',
      });
      final store2 = await LocalLicenseStore.open();
      final service2 = LicenseUnlockService(store2, deviceBindingService: fakeBinding);

      final result2 = await service2.activateUnlockCode(
        unlockCode: unlockCode,
        expectedEmail: 'astrologer@alp.com',
      );

      // Must fail with 1-device conflict error
      expect(result2, isA<LicenseUnlockFailure>());
      final failure = result2 as LicenseUnlockFailure;
      expect(failure.message, contains('மற்றொரு சாதனத்தில் பயன்பாட்டில் உள்ளது'));

      // Device 2 must remain free / not unlocked
      final active2 = await service2.loadActiveRecord();
      expect(active2, isNull);
    });

    test('Same Device 1 can re-activate or renew without being blocked', () async {
      final fakeBinding = FakeLicenseDeviceBindingService();
      final store = await LocalLicenseStore.open();
      final service = LicenseUnlockService(store, deviceBindingService: fakeBinding);

      final unlockCode = await SignedUnlockCodec.generateUnlockCode(
        request: LicenseRequest.parse(requestKey),
        subscriptionStartsAt: subscriptionStartsAt,
      );

      // First activation
      await service.activateUnlockCode(
        unlockCode: unlockCode,
        expectedEmail: 'astrologer@alp.com',
      );

      // Re-activation / renewal on same device
      final renewResult = await service.activateUnlockCode(
        unlockCode: unlockCode,
        expectedEmail: 'astrologer@alp.com',
      );

      expect(renewResult, isA<LicenseUnlockSuccess>());
    });

    test('Admin resetting on Cloud allows Device 2 to successfully claim license', () async {
      final fakeBinding = FakeLicenseDeviceBindingService();

      // Device 1 activates
      final store1 = await LocalLicenseStore.open();
      final service1 = LicenseUnlockService(store1, deviceBindingService: fakeBinding);
      final unlockCode = await SignedUnlockCodec.generateUnlockCode(
        request: LicenseRequest.parse(requestKey),
        subscriptionStartsAt: subscriptionStartsAt,
      );
      await service1.activateUnlockCode(
        unlockCode: unlockCode,
        expectedEmail: 'astrologer@alp.com',
      );

      // Admin resets device binding on cloud
      fakeBinding._cloudStore['astrologer@alp.com']!['activeDeviceId'] = null;

      // Device 2 now attempts activation
      SharedPreferences.setMockInitialValues({
        'app_device_fingerprint': 'alp-phone-new-device',
      });
      final store2 = await LocalLicenseStore.open();
      final service2 = LicenseUnlockService(store2, deviceBindingService: fakeBinding);

      final result2 = await service2.activateUnlockCode(
        unlockCode: unlockCode,
        expectedEmail: 'astrologer@alp.com',
      );

      expect(result2, isA<LicenseUnlockSuccess>());
      final active2 = await service2.loadActiveRecord();
      expect(active2, isNotNull);
    });

    test('Network error returns clear prompt requiring internet connection', () async {
      final fakeBinding = FakeLicenseDeviceBindingService()..simulateNetworkError = true;
      final store = await LocalLicenseStore.open();
      final service = LicenseUnlockService(store, deviceBindingService: fakeBinding);

      final unlockCode = await SignedUnlockCodec.generateUnlockCode(
        request: LicenseRequest.parse(requestKey),
        subscriptionStartsAt: subscriptionStartsAt,
      );

      final result = await service.activateUnlockCode(
        unlockCode: unlockCode,
        expectedEmail: 'astrologer@alp.com',
      );

      expect(result, isA<LicenseUnlockFailure>());
      final failure = result as LicenseUnlockFailure;
      expect(failure.message, contains('இணைய இணைப்பு'));
    });

    test('Background verification revokes local license if admin reset or transferred', () async {
      final fakeBinding = FakeLicenseDeviceBindingService();
      final store = await LocalLicenseStore.open();
      final service = LicenseUnlockService(store, deviceBindingService: fakeBinding);

      final unlockCode = await SignedUnlockCodec.generateUnlockCode(
        request: LicenseRequest.parse(requestKey),
        subscriptionStartsAt: subscriptionStartsAt,
      );

      final unlockResult = await service.activateUnlockCode(
        unlockCode: unlockCode,
        expectedEmail: 'astrologer@alp.com',
      );
      expect(unlockResult, isA<LicenseUnlockSuccess>());
      final record = (unlockResult as LicenseUnlockSuccess).record;

      // Simulate admin transferring to another device in cloud
      fakeBinding._cloudStore['astrologer@alp.com']!['activeDeviceId'] = 'another-phone';

      final isValid = await service.verifyDeviceBindingInBackground(record);
      expect(isValid, isFalse);

      // Local store should now be cleared
      final active = await service.loadActiveRecord();
      expect(active, isNull);
    });
  });
}

