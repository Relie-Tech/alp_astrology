import 'package:alp_domain/alp_domain.dart';

import '../contracts/navamsa_calculator.dart';

/// Placeholder implementation for navamsa calculator.
class NavamsaCalculatorPlaceholder implements NavamsaCalculator {
  /// Creates [NavamsaCalculatorPlaceholder].
  const NavamsaCalculatorPlaceholder();

  @override
  Future<HoroscopeResult> calculateNavamsa(BirthDetails birthDetails) {
    throw UnimplementedError('Navamsa formula is not implemented yet.');
  }
}

