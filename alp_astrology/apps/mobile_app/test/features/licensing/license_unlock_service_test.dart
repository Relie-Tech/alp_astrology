import 'package:alp_licensing/alp_licensing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alp_mobile_app/features/licensing/data/local_license_store.dart';
import 'package:alp_mobile_app/features/licensing/domain/license_unlock_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LicenseUnlockService.loadActiveRecord', () {
    const requestKey = '2.4.0::ADV7Day:tester@alp.com';
    final subscriptionStartsAt = DateTime.utc(2026, 6, 24, 10, 30);

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
    });

    test('re-verifies stored unlock code on load', () async {
      final store = await LocalLicenseStore.open();
      final fingerprint = await store.deviceFingerprint();
      final unlockCode = await SignedUnlockCodec.generateUnlockCode(
        request: LicenseRequest.parse(requestKey),
        subscriptionStartsAt: subscriptionStartsAt,
      );

      await store.saveRecord(
        LicenseRecord(
          licenseId: 'ADV7Day:tester@alp.com',
          deviceFingerprint: fingerprint,
          unlockCode: unlockCode,
          activatedAt: subscriptionStartsAt,
          expiresAt: subscriptionStartsAt.add(const Duration(days: 7)),
          planName: 'ADV7Day',
          isActive: true,
          subscriptionStartsAt: subscriptionStartsAt,
        ),
      );

      final service = LicenseUnlockService(store);
      final record = await service.loadActiveRecord(
        now: subscriptionStartsAt.add(const Duration(days: 1)),
      );

      expect(record, isNotNull);
      expect(record!.planName, 'ADV7Day');
      expect(record.expiresAt, DateTime.utc(2026, 7, 1, 10, 30));
    });

    test('clears license when signature is tampered', () async {
      final store = await LocalLicenseStore.open();
      final fingerprint = await store.deviceFingerprint();
      final unlockCode = await SignedUnlockCodec.generateUnlockCode(
        request: LicenseRequest.parse(requestKey),
        subscriptionStartsAt: subscriptionStartsAt,
      );

      await store.saveRecord(
        LicenseRecord(
          licenseId: 'ADV7Day:tester@alp.com',
          deviceFingerprint: fingerprint,
          unlockCode: '${unlockCode.substring(0, unlockCode.length - 4)}XXXX',
          activatedAt: subscriptionStartsAt,
          expiresAt: subscriptionStartsAt.add(const Duration(days: 7)),
          planName: 'ADV7Day',
          isActive: true,
          subscriptionStartsAt: subscriptionStartsAt,
        ),
      );

      final service = LicenseUnlockService(store);
      final record = await service.loadActiveRecord(
        now: subscriptionStartsAt.add(const Duration(days: 1)),
      );

      expect(record, isNull);
      expect(store.readStoredRecord(), isNull);
    });

    test('clears license when device fingerprint mismatches', () async {
      final store = await LocalLicenseStore.open();
      final unlockCode = await SignedUnlockCodec.generateUnlockCode(
        request: LicenseRequest.parse(requestKey),
        subscriptionStartsAt: subscriptionStartsAt,
      );

      await store.saveRecord(
        LicenseRecord(
          licenseId: 'ADV7Day:tester@alp.com',
          deviceFingerprint: 'other-device',
          unlockCode: unlockCode,
          activatedAt: subscriptionStartsAt,
          expiresAt: subscriptionStartsAt.add(const Duration(days: 7)),
          planName: 'ADV7Day',
          isActive: true,
          subscriptionStartsAt: subscriptionStartsAt,
        ),
      );

      final service = LicenseUnlockService(store);
      final record = await service.loadActiveRecord(
        now: subscriptionStartsAt.add(const Duration(days: 1)),
      );

      expect(record, isNull);
      expect(store.readStoredRecord(), isNull);
    });
  });
}
