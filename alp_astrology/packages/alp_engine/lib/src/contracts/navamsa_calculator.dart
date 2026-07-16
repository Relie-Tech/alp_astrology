import 'package:alp_domain/alp_domain.dart';

/// Contract for navamsa calculation.
abstract class NavamsaCalculator {
  /// Calculates navamsa result for a birth profile.
  Future<HoroscopeResult> calculateNavamsa(BirthDetails birthDetails);
}

