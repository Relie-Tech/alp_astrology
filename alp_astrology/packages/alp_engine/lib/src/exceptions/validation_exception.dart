import 'astrology_engine_exception.dart';

/// Thrown when calculation input validation fails.
class ValidationException extends AstrologyEngineException {
  /// Creates [ValidationException].
  const ValidationException(super.message);
}

