import 'package:alp_licensing/alp_licensing.dart';
import 'package:alp_mobile_app/features/training_videos/services/training_license_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TrainingLicenseService QA & Business Logic Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Initial state should be UnlicensedTrainingState', () async {
      final service = await TrainingLicenseService.create();
      final state = await service.getCurrentState();
      expect(state, isA<UnlicensedTrainingState>());
    });

    test('Activates valid 90-day training key successfully', () async {
      final email = 'student@alp.com';
      final request = LicenseRequest(
        version: '1.0.0',
        productCode: 'TRN90Day',
        email: email,
      );
      final startsAt = DateTime.now().toUtc();
      final key = await SignedUnlockCodec.generateUnlockCode(
        request: request,
        subscriptionStartsAt: startsAt,
      );

      final service = await TrainingLicenseService.create();
      final active = await service.activateKey(email: email, key: key);

      expect(active.email, equals(email));
      expect(active.daysRemaining, greaterThanOrEqualTo(89));
      expect(active.daysRemaining, lessThanOrEqualTo(90));

      final persistedState = await service.getCurrentState();
      expect(persistedState, isA<ActiveTrainingState>());
    });

    test('Activates student key with 2.4.0::ALP3TBsc3 format (e.g. veettusamayalhub@gmail.com)', () async {
      const email = 'veettusamayalhub@gmail.com';
      final request = LicenseRequest.parse('2.4.0::ALP3TBsc3:$email');
      final startsAt = DateTime.now().toUtc();
      final key = await SignedUnlockCodec.generateUnlockCode(
        request: request,
        subscriptionStartsAt: startsAt,
      );

      final service = await TrainingLicenseService.create();
      final active = await service.activateKey(email: email, key: key);

      expect(active.email, equals(email));
      expect(active.daysRemaining, greaterThanOrEqualTo(89));
      expect(active.daysRemaining, lessThanOrEqualTo(93));

      final persistedState = await service.getCurrentState();
      expect(persistedState, isA<ActiveTrainingState>());
    });

    test('Rejects key if email does not match', () async {
      final request = LicenseRequest(
        version: '1.0.0',
        productCode: 'TRN90Day',
        email: 'student1@alp.com',
      );
      final key = await SignedUnlockCodec.generateUnlockCode(
        request: request,
        subscriptionStartsAt: DateTime.now().toUtc(),
      );

      final service = await TrainingLicenseService.create();
      expect(
        () => service.activateKey(email: 'different@alp.com', key: key),
        throwsA(isA<FormatException>()),
      );
    });

    test('Rejects non-training software license keys', () async {
      final email = 'user@alp.com';
      final request = LicenseRequest(
        version: '1.0.0',
        productCode: 'ADVLife',
        email: email,
      );
      final key = await SignedUnlockCodec.generateUnlockCode(
        request: request,
        subscriptionStartsAt: DateTime.now().toUtc(),
      );

      final service = await TrainingLicenseService.create();
      expect(
        () => service.activateKey(email: email, key: key),
        throwsA(isA<FormatException>()),
      );
    });

    test('Detects expired license when 90 days have passed', () async {
      final email = 'student_expired@alp.com';
      final request = LicenseRequest(
        version: '1.0.0',
        productCode: 'TRN90Day',
        email: email,
      );
      // Started 100 days ago
      final pastStart = DateTime.now().toUtc().subtract(const Duration(days: 100));
      final expiredKey = await SignedUnlockCodec.generateUnlockCode(
        request: request,
        subscriptionStartsAt: pastStart,
      );

      final service = await TrainingLicenseService.create();
      // Trying to activate an expired key throws error
      expect(
        () => service.activateKey(email: email, key: expiredKey),
        throwsA(isA<FormatException>()),
      );
    });

    test('clearLicense resets state to UnlicensedTrainingState', () async {
      final email = 'student_logout@alp.com';
      final request = LicenseRequest(
        version: '1.0.0',
        productCode: 'TRN90Day',
        email: email,
      );
      final key = await SignedUnlockCodec.generateUnlockCode(
        request: request,
        subscriptionStartsAt: DateTime.now().toUtc(),
      );

      final service = await TrainingLicenseService.create();
      await service.activateKey(email: email, key: key);

      expect(await service.getCurrentState(), isA<ActiveTrainingState>());

      await service.clearLicense();
      expect(await service.getCurrentState(), isA<UnlicensedTrainingState>());
    });
  });
}
