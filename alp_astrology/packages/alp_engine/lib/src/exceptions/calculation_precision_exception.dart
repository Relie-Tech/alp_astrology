import 'astrology_engine_exception.dart';

/// Thrown when injected birth lagna drifts from an ephemeris-derived value.
class CalculationPrecisionException extends AstrologyEngineException {
  /// Creates [CalculationPrecisionException].
  CalculationPrecisionException({
    required this.inputLagnaLongitude,
    required this.calculatedLagnaLongitude,
    required this.deltaDegrees,
    this.toleranceDegrees = 0.0001,
  }) : super(
          'Birth lagna precision drift ${deltaDegrees.toStringAsFixed(6)}° '
          'exceeds tolerance ${toleranceDegrees}° '
          '(input=${inputLagnaLongitude.toStringAsFixed(6)}°, '
          'calculated=${calculatedLagnaLongitude.toStringAsFixed(6)}°).',
        );

  /// Lagna longitude supplied by the user at calculation time.
  final double inputLagnaLongitude;

  /// Lagna longitude computed from Swiss Ephemeris at birth.
  final double calculatedLagnaLongitude;

  /// Absolute shortest-arc delta in degrees.
  final double deltaDegrees;

  /// Maximum allowed drift in degrees.
  final double toleranceDegrees;
}
