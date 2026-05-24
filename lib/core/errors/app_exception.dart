/// Sealed hierarchy describing every recoverable failure the API layer
/// can produce. Repositories return a [Result] wrapping one of these,
/// so UI code never sees a raw [DioException] or platform error.
sealed class AppException implements Exception {
  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  const AppException(this.message, {this.cause, this.stackTrace});

  @override
  String toString() => '$runtimeType: $message';
}

/// Device is offline / DNS failure / connection refused.
class NetworkException extends AppException {
  const NetworkException({
    String message = 'No internet connection',
    Object? cause,
    StackTrace? stackTrace,
  }) : super(message, cause: cause, stackTrace: stackTrace);
}

/// Connect / send / receive timed out.
class TimeoutException extends AppException {
  const TimeoutException({
    String message = 'Request timed out',
    Object? cause,
    StackTrace? stackTrace,
  }) : super(message, cause: cause, stackTrace: stackTrace);
}

/// 5xx response or a non-2xx the client doesn't have a more specific
/// type for. [statusCode] may be null when the response was malformed.
class ServerException extends AppException {
  final int? statusCode;

  const ServerException({
    required String message,
    this.statusCode,
    Object? cause,
    StackTrace? stackTrace,
  }) : super(message, cause: cause, stackTrace: stackTrace);
}

/// 401 — token missing, expired, or rejected by the backend.
class UnauthorizedException extends AppException {
  const UnauthorizedException({
    String message = 'Session expired. Please sign in again.',
    Object? cause,
    StackTrace? stackTrace,
  }) : super(message, cause: cause, stackTrace: stackTrace);
}

/// 403 — authenticated but not allowed.
class ForbiddenException extends AppException {
  const ForbiddenException({
    String message = 'You do not have permission to do that.',
    Object? cause,
    StackTrace? stackTrace,
  }) : super(message, cause: cause, stackTrace: stackTrace);
}

/// 404.
class NotFoundException extends AppException {
  const NotFoundException({
    String message = 'Not found',
    Object? cause,
    StackTrace? stackTrace,
  }) : super(message, cause: cause, stackTrace: stackTrace);
}

/// 422 — Laravel field-level validation failure.
/// [errors] maps field name → list of error messages, mirroring the
/// `errors` key in a Laravel ValidationException response.
class ValidationException extends AppException {
  final Map<String, List<String>> errors;

  const ValidationException({
    String message = 'Validation failed',
    this.errors = const {},
    Object? cause,
    StackTrace? stackTrace,
  }) : super(message, cause: cause, stackTrace: stackTrace);

  /// First message for [field], or null. Convenience for surfacing
  /// the most relevant string in a form input helper.
  String? firstErrorFor(String field) {
    final list = errors[field];
    if (list == null || list.isEmpty) return null;
    return list.first;
  }

  /// Flat list of every error across every field — useful for snackbars.
  List<String> get allErrors =>
      errors.values.expand((messages) => messages).toList();
}

/// Request was cancelled by the caller (e.g. screen disposed).
class CancelledException extends AppException {
  const CancelledException({
    String message = 'Request cancelled',
    Object? cause,
    StackTrace? stackTrace,
  }) : super(message, cause: cause, stackTrace: stackTrace);
}

/// Catch-all for anything we couldn't classify.
class UnknownException extends AppException {
  const UnknownException({
    String message = 'Something went wrong',
    Object? cause,
    StackTrace? stackTrace,
  }) : super(message, cause: cause, stackTrace: stackTrace);
}
