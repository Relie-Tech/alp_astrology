import 'package:alp_domain/alp_domain.dart';

/// Base contract for astrology computation engines.
abstract class AstrologyEngine {
  /// Generates a high-level horoscope result.
  Future<HoroscopeResult> generateHoroscope(BirthDetails birthDetails);
}

