/// Base exception for ALP engine architecture.
class AstrologyEngineException implements Exception {
  /// Creates [AstrologyEngineException].
  const AstrologyEngineException(this.message);

  /// Human-readable exception message.
  final String message;

  @override
  String toString() => 'AstrologyEngineException: $message';
}

