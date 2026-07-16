import 'package:alp_database/alp_database.dart';

/// Local datasource contract for horoscope persistence.
abstract class HoroscopeLocalDataSource {
  /// Saves horoscope calculation snapshot.
  Future<void> saveHoroscope(HoroscopeCollection horoscope);

  /// Fetches all horoscope snapshots for a client.
  Future<List<HoroscopeCollection>> getByClientId(String clientId);

  /// Fetches one horoscope by external id.
  Future<HoroscopeCollection?> getByHoroscopeId(String horoscopeId);
}

