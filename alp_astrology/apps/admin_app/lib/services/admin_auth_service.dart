import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/admin_config.dart';

class AdminAuthService {
  static const _sessionKey = 'admin_authenticated';
  static const _currentPinKey = 'admin_logged_in_pin';
  static bool _inMemoryAuthenticated = false;
  static String? _currentPin;

  static String? get currentPin => _currentPin;
  static bool get isMasterAdmin => _currentPin == AdminConfig.masterAdminPin;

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
      _currentPin = prefs.getString(_currentPinKey);
      return stored;
    } catch (e) {
      debugPrint('AdminAuthService.isAuthenticated fallback: $e');
      return _inMemoryAuthenticated;
    }
  }

  static Future<bool> login(String pin) async {
    final cleaned = pin.trim();
    if (!AdminConfig.authorizedPins.contains(cleaned)) {
      return false;
    }
    _inMemoryAuthenticated = true;
    _currentPin = cleaned;
    // Persist session in background without blocking login
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 1),
      );
      await prefs.setBool(_sessionKey, true);
      await prefs.setString(_currentPinKey, cleaned);
    } catch (e) {
      debugPrint('AdminAuthService.login persist fallback: $e');
    }
    return true;
  }

  static Future<void> logout() async {
    _inMemoryAuthenticated = false;
    _currentPin = null;
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 1),
      );
      await prefs.setBool(_sessionKey, false);
      await prefs.remove(_currentPinKey);
    } catch (e) {
      debugPrint('AdminAuthService.logout persist fallback: $e');
    }
  }
}
