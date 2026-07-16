import 'package:alp_domain/alp_domain.dart';

import '../contracts/dasha_calculator.dart';

/// Placeholder implementation for dasha calculator.
class DashaCalculatorPlaceholder implements DashaCalculator {
  /// Creates [DashaCalculatorPlaceholder].
  const DashaCalculatorPlaceholder();

  @override
  Future<List<DashaResult>> calculateDasha(BirthDetails birthDetails) {
    throw UnimplementedError('Dasha formula is not implemented yet.');
  }
}

