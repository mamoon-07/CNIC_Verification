/// Custom exception for NADRA Verisys API errors
class VerisysException implements Exception {
  /// Error message
  final String message;

  /// HTTP status code (if applicable)
  final int? statusCode;

  /// Original error (if any)
  final dynamic originalError;

  VerisysException({
    required this.message,
    this.statusCode,
    this.originalError,
  });

  @override
  String toString() {
    if (statusCode != null) {
      return 'VerisysException [$statusCode]: $message';
    }
    return 'VerisysException: $message';
  }
}
