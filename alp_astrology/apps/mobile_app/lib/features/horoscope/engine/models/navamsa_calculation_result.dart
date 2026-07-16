import 'navamsa_position.dart';

/// Output of Navamsa (D9) calculation.
class NavamsaCalculationResult {
  /// Creates [NavamsaCalculationResult].
  const NavamsaCalculationResult({
    required this.positions,
  });

  /// Navamsa positions for grahas and lagna.
  final List<NavamsaPosition> positions;
}
