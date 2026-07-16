import 'package:alp_domain/alp_domain.dart';

import '../contracts/lagnam_calculator.dart';

/// Placeholder implementation for lagnam calculator.
class LagnamCalculatorPlaceholder implements LagnamCalculator {
  /// Creates [LagnamCalculatorPlaceholder].
  const LagnamCalculatorPlaceholder();

  @override
  Future<HoroscopeResult> calculateLagnam(BirthDetails birthDetails) {
    throw UnimplementedError('Lagnam formula is not implemented yet.');
  }
}

