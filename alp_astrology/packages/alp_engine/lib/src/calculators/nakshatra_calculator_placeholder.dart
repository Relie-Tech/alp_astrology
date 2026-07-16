import 'package:alp_domain/alp_domain.dart';

import '../contracts/nakshatra_calculator.dart';

/// Placeholder implementation for nakshatra calculator.
class NakshatraCalculatorPlaceholder implements NakshatraCalculator {
  /// Creates [NakshatraCalculatorPlaceholder].
  const NakshatraCalculatorPlaceholder();

  @override
  Future<HoroscopeResult> calculateNakshatra(BirthDetails birthDetails) {
    throw UnimplementedError('Nakshatra formula is not implemented yet.');
  }
}

