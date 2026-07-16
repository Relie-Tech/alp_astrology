import 'package:shared_preferences/shared_preferences.dart';

import '../config/admin_config.dart';

class AdminAuthService {
  static const _sessionKey = 'admin_authenticated';

  static Future<bool> isAuthenticated() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_sessionKey) ?? false;
  }

  static Future<bool> login(String pin) async {
    if (pin.trim() != AdminConfig.adminPin) {
      return false;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_sessionKey, true);
    return true;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_sessionKey, false);
  }
}
