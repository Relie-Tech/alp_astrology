import 'package:alp_admin_app/services/unlock_generator_service.dart';
import 'package:alp_licensing/alp_licensing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Basic Astrology Software Lifetime License QA Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    const testWireKey = '3.4.0::ADVLife:customer@example.com';
    const legacyWireKey = '2.4.0::ALPASBasic:customer@example.com';

    test('Software License: always generates Lifetime license expiring on 2099-12-31', () async {
      final service = await UnlockGeneratorService.open();
      final result = await service.generateNew(testWireKey);

      expect(result.request.email, equals('customer@example.com'));
      expect(result.request.isLifetimePlan, isTrue);
      expect(result.expiresAt, equals(DateTime.utc(2099, 12, 31, 23, 59, 59)));

      // Verify token cryptographic signature and expiry
      final token = await SignedUnlockCodec.verifyUnlockCode(result.unlockCode);
      expect(token.email, equals('customer@example.com'));
      expect(token.expiresAt.year, equals(2099));
    });

    test('Legacy wire key is automatically upgraded to Lifetime license', () async {
      final service = await UnlockGeneratorService.open();
      final result = await service.generateNew(legacyWireKey);

      expect(result.request.email, equals('customer@example.com'));
      expect(result.request.isLifetimePlan, isTrue);
      expect(result.expiresAt, equals(DateTime.utc(2099, 12, 31, 23, 59, 59)));

      final token = await SignedUnlockCodec.verifyUnlockCode(result.unlockCode);
      expect(token.email, equals('customer@example.com'));
      expect(token.expiresAt.year, equals(2099));
    });

    test('Training keys retain 90-day validity for students', () async {
      final service = await UnlockGeneratorService.open();
      final result = await service.generateTrainingKey(
        requestOrEmail: 'student@example.com',
      );

      expect(result.request.email, equals('student@example.com'));
      expect(result.request.isTrainingPlan, isTrue);
      final daysDiff = result.expiresAt.difference(result.subscriptionStartsAt).inDays;
      expect(daysDiff, greaterThanOrEqualTo(89));
      expect(daysDiff, lessThanOrEqualTo(93));
    });
  });
}
