import 'package:alp_domain/alp_domain.dart';

/// Input model for running the astrology calculation pipeline.
class CalculationRequest {
  /// Creates an immutable [CalculationRequest].
  const CalculationRequest({
    required this.clientProfile,
    this.requestId,
    this.requestedAt,
  });

  /// Target client profile.
  final ClientProfile clientProfile;

  /// Optional external request identifier.
  final String? requestId;

  /// Optional request timestamp.
  final DateTime? requestedAt;
}

