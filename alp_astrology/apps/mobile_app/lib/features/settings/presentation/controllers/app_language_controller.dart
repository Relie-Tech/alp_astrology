import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Shared app language state for lightweight UI localization toggles.
final ValueNotifier<String> appLanguageNotifier = ValueNotifier<String>('ta');
final ValueNotifier<bool> keepScreenOnNotifier = ValueNotifier<bool>(false);

const _languageKey = 'app_language_code';
const _keepScreenOnKey = 'keep_screen_on';
Future<void> loadAppPreferences() async {
  final prefs = await SharedPreferences.getInstance();
  appLanguageNotifier.value = prefs.getString(_languageKey) ?? 'ta';
  keepScreenOnNotifier.value = prefs.getBool(_keepScreenOnKey) ?? false;
  try {
    await WakelockPlus.toggle(enable: keepScreenOnNotifier.value);
  } catch (e) {
    debugPrint('[Wakelock] toggle skipped during early init: $e');
  }
}

Future<void> setAppLanguage(String languageCode) async {
  appLanguageNotifier.value = languageCode;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_languageKey, languageCode);
}

Future<void> setKeepScreenOn(bool enabled) async {
  keepScreenOnNotifier.value = enabled;
  await WakelockPlus.toggle(enable: enabled);
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_keepScreenOnKey, enabled);
}

