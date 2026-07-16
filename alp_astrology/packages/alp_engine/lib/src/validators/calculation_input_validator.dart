import 'package:alp_domain/alp_domain.dart';

/// Validates pipeline input before calculations start.
abstract class CalculationInputValidator {
  /// Validates a [ClientProfile] for calculation readiness.
  ///
  /// Throws domain-specific exceptions on invalid input.
  void validate(ClientProfile clientProfile);
}

