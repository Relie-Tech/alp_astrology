import 'package:alp_domain/alp_domain.dart';

/// Contract for dasha timeline calculation.
abstract class DashaCalculator {
  /// Calculates dasha timeline for birth details.
  Future<List<DashaResult>> calculateDasha(BirthDetails birthDetails);
}

