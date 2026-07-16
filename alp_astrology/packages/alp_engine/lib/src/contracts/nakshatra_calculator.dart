import 'package:alp_domain/alp_domain.dart';

/// Contract for nakshatra calculation.
abstract class NakshatraCalculator {
  /// Calculates nakshatra context for a birth profile.
  Future<HoroscopeResult> calculateNakshatra(BirthDetails birthDetails);
}

