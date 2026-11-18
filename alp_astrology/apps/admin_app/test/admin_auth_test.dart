import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:alp_admin_app/config/admin_config.dart';
import 'package:alp_admin_app/services/admin_auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    await AdminAuthService.logout();
  });

  group('AdminAuthService Multiple PIN Authentication', () {
    test('authenticates with master admin PIN 862400', () async {
      final success = await AdminAuthService.login('862400');
      expect(success, isTrue);
      expect(await AdminAuthService.isAuthenticated(), isTrue);
      expect(AdminAuthService.currentPin, '862400');
      expect(AdminAuthService.isMasterAdmin, isTrue);
    });

    test('authenticates with secondary admin PIN 556156', () async {
      final success = await AdminAuthService.login('556156');
      expect(success, isTrue);
      expect(await AdminAuthService.isAuthenticated(), isTrue);
      expect(AdminAuthService.currentPin, '556156');
      expect(AdminAuthService.isMasterAdmin, isFalse);
    });

    test('rejects unauthorized PIN', () async {
      final success = await AdminAuthService.login('123456');
      expect(success, isFalse);
    });

    test('logout clears credentials', () async {
      await AdminAuthService.login('556156');
      expect(await AdminAuthService.isAuthenticated(), isTrue);

      await AdminAuthService.logout();
      expect(await AdminAuthService.isAuthenticated(), isFalse);
      expect(AdminAuthService.currentPin, isNull);
    });
  });
}

