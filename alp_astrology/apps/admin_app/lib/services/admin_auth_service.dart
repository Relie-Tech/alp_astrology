import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/admin_config.dart';

class AdminAuthService {
  static const _sessionKey = 'admin_authenticated';
  static bool _inMemoryAuthenticated = false;

  static Future<bool> isAuthenticated() async {
    if (_inMemoryAuthenticated) {
      return true;
    }
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 1),
      );
      final stored = prefs.getBool(_sessionKey) ?? false;
      _inMemoryAuthenticated = stored;
      return stored;
    } catch (e) {
      debugPrint('AdminAuthService.isAuthenticated fallback: $e');
      return _inMemoryAuthenticated;
    }
  }

  static Future<bool> login(String pin) async {
    final cleaned = pin.trim();
    if (cleaned != AdminConfig.adminPin) {
      return false;
    }
    _inMemoryAuthenticated = true;
    // Persist session in background without blocking login
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 1),
      );
      await prefs.setBool(_sessionKey, true);
    } catch (e) {
      debugPrint('AdminAuthService.login persist fallback: $e');
    }
    return true;
  }

  static Future<void> logout() async {
    _inMemoryAuthenticated = false;
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 1),
      );
      await prefs.setBool(_sessionKey, false);
    } catch (e) {
      debugPrint('AdminAuthService.logout persist fallback: $e');
    }
  }
}
