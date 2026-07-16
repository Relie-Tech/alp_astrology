import 'package:alp_domain/alp_domain.dart';

/// Contract for lagnam calculation.
abstract class LagnamCalculator {
  /// Calculates lagnam data from birth details.
  Future<HoroscopeResult> calculateLagnam(BirthDetails birthDetails);
}

