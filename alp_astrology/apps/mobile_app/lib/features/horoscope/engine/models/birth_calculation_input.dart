import '../models/engine_calculation_request.dart';

/// Shared birth input passed through calculator stages.
class BirthCalculationInput {
  /// Creates [BirthCalculationInput].
  const BirthCalculationInput({
    required this.request,
  });

  /// Neutral engine request derived from app birth details.
  final EngineCalculationRequest request;
}
