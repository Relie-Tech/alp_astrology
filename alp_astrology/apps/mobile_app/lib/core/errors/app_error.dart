/// Base error type placeholder for app layer.
class AppError implements Exception {
  /// Creates [AppError].
  const AppError(this.message);

  /// Error message.
  final String message;
}

