/// Domain repository abstraction for horoscope feature.
abstract class HoroscopeRepository {
  /// Stores horoscope calculation output.
  Future<void> saveHoroscopeResult();

  /// Returns all calculations for a client.
  Future<List<Object>> getHoroscopesByClient(String clientId);
}

