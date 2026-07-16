/// Logging contract used by the calculation pipeline.
abstract class PipelineLogger {
  /// Records an informational pipeline event.
  void info(String message);

  /// Records a warning pipeline event.
  void warning(String message);

  /// Records an error pipeline event.
  void error(String message, {Object? cause, StackTrace? stackTrace});
}

