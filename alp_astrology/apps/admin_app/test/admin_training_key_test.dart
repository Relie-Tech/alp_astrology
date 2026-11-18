import 'package:alp_admin_app/services/unlock_generator_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Admin Training Key Generator QA Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Generates unlock code from student wire key (e.g. 3.4.0::ALP3TBsc3:veettusamayalhub@gmail.com)', () async {
      final service = await UnlockGeneratorService.open();
      const requestWireKey = '3.4.0::ALP3TBsc3:veettusamayalhub@gmail.com';

      final result = await service.generateTrainingKey(
        requestOrEmail: requestWireKey,
      );

      expect(result.request.email, equals('veettusamayalhub@gmail.com'));
      expect(result.request.productCode, equals('ALP3TBsc3'));
      expect(result.request.isTrainingPlan, isTrue);
      expect(result.unlockCode, isNotEmpty);
      expect(result.unlockCode.startsWith('ALP2.'), isTrue);

      final daysDiff = result.expiresAt.difference(result.subscriptionStartsAt).inDays;
      expect(daysDiff, greaterThanOrEqualTo(89));
      expect(daysDiff, lessThanOrEqualTo(93));
    });

    test('Generates 90-day training key from plain email with default ALP3TBsc3', () async {
      final service = await UnlockGeneratorService.open();
      final result = await service.generateTrainingKey(
        requestOrEmail: 'student@example.com',
      );

      expect(result.request.email, equals('student@example.com'));
      expect(result.request.productCode, equals('ALP3TBsc3'));
      expect(result.request.isTrainingPlan, isTrue);
      expect(result.unlockCode, isNotEmpty);
      expect(result.unlockCode.startsWith('ALP2.'), isTrue);
    });

    test('Rejects invalid email format', () async {
      final service = await UnlockGeneratorService.open();
      expect(
        () => service.generateTrainingKey(requestOrEmail: 'invalid_email'),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
