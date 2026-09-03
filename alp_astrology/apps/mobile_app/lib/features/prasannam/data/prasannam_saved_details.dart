import 'package:shared_preferences/shared_preferences.dart';

/// Persisted Prasannam form details when "Save details" is checked.
class PrasannamSavedDetails {
  const PrasannamSavedDetails({
    required this.prashnaNumber,
    required this.country,
    required this.state,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.timezone,
  });

  final int prashnaNumber;
  final String country;
  final String state;
  final String city;
  final double latitude;
  final double longitude;
  final String timezone;

  static const _prefix = 'prasannam_saved_';
  static const _keyEnabled = '${_prefix}enabled';
  static const _keyNumber = '${_prefix}number';
  static const _keyCountry = '${_prefix}country';
  static const _keyState = '${_prefix}state';
  static const _keyCity = '${_prefix}city';
  static const _keyLat = '${_prefix}lat';
  static const _keyLon = '${_prefix}lon';
  static const _keyTimezone = '${_prefix}timezone';

  static Future<PrasannamSavedDetails?> load() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_keyEnabled) != true) {
      return null;
    }
    final number = prefs.getInt(_keyNumber);
    final country = prefs.getString(_keyCountry);
    final state = prefs.getString(_keyState);
    final city = prefs.getString(_keyCity);
    final lat = prefs.getDouble(_keyLat);
    final lon = prefs.getDouble(_keyLon);
    final timezone = prefs.getString(_keyTimezone);
    if (number == null ||
        country == null ||
        state == null ||
        city == null ||
        lat == null ||
        lon == null ||
        timezone == null) {
      return null;
    }
    return PrasannamSavedDetails(
      prashnaNumber: number,
      country: country,
      state: state,
      city: city,
      latitude: lat,
      longitude: lon,
      timezone: timezone,
    );
  }

  static Future<void> save(PrasannamSavedDetails details) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEnabled, true);
    await prefs.setInt(_keyNumber, details.prashnaNumber);
    await prefs.setString(_keyCountry, details.country);
    await prefs.setString(_keyState, details.state);
    await prefs.setString(_keyCity, details.city);
    await prefs.setDouble(_keyLat, details.latitude);
    await prefs.setDouble(_keyLon, details.longitude);
    await prefs.setString(_keyTimezone, details.timezone);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyEnabled);
    await prefs.remove(_keyNumber);
    await prefs.remove(_keyCountry);
    await prefs.remove(_keyState);
    await prefs.remove(_keyCity);
    await prefs.remove(_keyLat);
    await prefs.remove(_keyLon);
    await prefs.remove(_keyTimezone);
  }
}
