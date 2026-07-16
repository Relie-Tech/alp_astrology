import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/ayanamsa_preference_mapper.dart';
import '../../domain/calculation_preference_mapper.dart';

/// Calculation preferences used by Panchangam (hora, sunrise) and horoscope.
final ValueNotifier<String> horaFormulaNotifier =
    ValueNotifier<String>('sunrise_to_sunrise');
final ValueNotifier<String> sunriseMethodNotifier =
    ValueNotifier<String>('tip');
final ValueNotifier<String> ayanamsaPreferenceNotifier =
    ValueNotifier<String>(AyanamsaPreferenceMapper.defaultPreferenceId);
final ValueNotifier<String> bhavaStyleNotifier =
    ValueNotifier<String>(CalculationPreferenceMapper.defaultBhavaStyleId);
final ValueNotifier<String> lunarNodeNotifier =
    ValueNotifier<String>(CalculationPreferenceMapper.defaultLunarNodeId);
final ValueNotifier<double> customAyanamsaDegreesNotifier =
    ValueNotifier<double>(0);
final ValueNotifier<bool> customAyanamsaSubtractNotifier =
    ValueNotifier<bool>(false);

const _horaFormulaKey = 'hora_formula';
const _sunriseMethodKey = 'sunrise_method';
const _ayanamsaKey = 'ayanamsa';
const _bhavaStyleKey = 'bhava_style';
const _lunarNodeKey = 'lunar_node';
const _customAyanamsaDegreesKey = 'custom_ayanamsa_degrees';
const _customAyanamsaSubtractKey = 'custom_ayanamsa_subtract';

Future<void> loadCalculationPreferences() async {
  final prefs = await SharedPreferences.getInstance();
  horaFormulaNotifier.value =
      prefs.getString(_horaFormulaKey) ?? 'sunrise_to_sunrise';
  sunriseMethodNotifier.value = prefs.getString(_sunriseMethodKey) ?? 'tip';
  ayanamsaPreferenceNotifier.value =
      prefs.getString(_ayanamsaKey) ??
          AyanamsaPreferenceMapper.defaultPreferenceId;
  bhavaStyleNotifier.value =
      prefs.getString(_bhavaStyleKey) ??
          CalculationPreferenceMapper.defaultBhavaStyleId;
  lunarNodeNotifier.value =
      prefs.getString(_lunarNodeKey) ??
          CalculationPreferenceMapper.defaultLunarNodeId;
  customAyanamsaDegreesNotifier.value =
      prefs.getDouble(_customAyanamsaDegreesKey) ?? 0;
  customAyanamsaSubtractNotifier.value =
      prefs.getBool(_customAyanamsaSubtractKey) ?? false;
}

Future<void> setHoraFormula(String formula) async {
  horaFormulaNotifier.value = formula;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_horaFormulaKey, formula);
}

Future<void> setSunriseMethod(String method) async {
  sunriseMethodNotifier.value = method;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_sunriseMethodKey, method);
}

Future<void> setAyanamsaPreference(String preferenceId) async {
  ayanamsaPreferenceNotifier.value = preferenceId;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_ayanamsaKey, preferenceId);
}

Future<void> setBhavaStyle(String bhavaStyleId) async {
  bhavaStyleNotifier.value = bhavaStyleId;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_bhavaStyleKey, bhavaStyleId);
}

Future<void> setLunarNodeCalculation(String lunarNodeId) async {
  lunarNodeNotifier.value = lunarNodeId;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_lunarNodeKey, lunarNodeId);
}

Future<void> setCustomAyanamsaAdjustment({
  required double degrees,
  required bool subtract,
}) async {
  customAyanamsaDegreesNotifier.value = degrees;
  customAyanamsaSubtractNotifier.value = subtract;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setDouble(_customAyanamsaDegreesKey, degrees);
  await prefs.setBool(_customAyanamsaSubtractKey, subtract);
}
