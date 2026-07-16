import 'package:alp_domain/alp_domain.dart';

/// Contract for dasha timeline generation.
abstract class DashaEngine {
  /// Computes dasha timeline data for the given birth details.
  Future<List<DashaResult>> generateDashaTimeline(BirthDetails birthDetails);
}

