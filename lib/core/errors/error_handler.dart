import 'package:dio/dio.dart';

import 'app_exception.dart';

/// Converts low-level [DioException]s and arbitrary errors into the
/// app's [AppException] hierarchy. The Dio [ErrorInterceptor] funnels
/// every failure through here so repositories see a single, typed
/// error surface.
class ErrorHandler {
  ErrorHandler._();

  static AppException handle(Object error, [StackTrace? stackTrace]) {
    if (error is AppException) return error;
    if (error is DioException) return _fromDio(error, stackTrace);
    return UnknownException(
      message: error.toString(),
      cause: error,
      stackTrace: stackTrace,
    );
  }

  static AppException _fromDio(DioException error, StackTrace? stackTrace) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return TimeoutException(cause: error, stackTrace: stackTrace);

      case DioExceptionType.connectionError:
        return NetworkException(cause: error, stackTrace: stackTrace);

      case DioExceptionType.cancel:
        return CancelledException(cause: error, stackTrace: stackTrace);

      case DioExceptionType.badCertificate:
        return NetworkException(
          message: 'Server certificate could not be validated',
          cause: error,
          stackTrace: stackTrace,
        );

      case DioExceptionType.badResponse:
        return _fromResponse(error, stackTrace);

      case DioExceptionType.unknown:
        return UnknownException(
          message: error.message ?? 'Unexpected error',
          cause: error,
          stackTrace: stackTrace,
        );
    }
  }

  static AppException _fromResponse(
    DioException error,
    StackTrace? stackTrace,
  ) {
    final response = error.response;
    final statusCode = response?.statusCode;
    final data = response?.data;
    final message = _extractMessage(data) ?? error.message ?? 'Request failed';

    switch (statusCode) {
      case 400:
        return ServerException(
          message: message,
          statusCode: statusCode,
          cause: error,
          stackTrace: stackTrace,
        );
      case 401:
        return UnauthorizedException(
          message: message,
          cause: error,
          stackTrace: stackTrace,
        );
      case 403:
        return ForbiddenException(
          message: message,
          cause: error,
          stackTrace: stackTrace,
        );
      case 404:
        return NotFoundException(
          message: message,
          cause: error,
          stackTrace: stackTrace,
        );
      case 422:
        return ValidationException(
          message: message,
          errors: _extractValidationErrors(data),
          cause: error,
          stackTrace: stackTrace,
        );
      default:
        if (statusCode != null && statusCode >= 500) {
          return ServerException(
            message: 'Server error. Please try again shortly.',
            statusCode: statusCode,
            cause: error,
            stackTrace: stackTrace,
          );
        }
        return ServerException(
          message: message,
          statusCode: statusCode,
          cause: error,
          stackTrace: stackTrace,
        );
    }
  }

  static String? _extractMessage(dynamic data) {
    if (data is Map) {
      final raw = data['message'] ?? data['error'];
      if (raw is String && raw.isNotEmpty) return raw;
    }
    if (data is String && data.isNotEmpty) return data;
    return null;
  }

  static Map<String, List<String>> _extractValidationErrors(dynamic data) {
    if (data is! Map) return const {};
    final errors = data['errors'];
    if (errors is! Map) return const {};
    final result = <String, List<String>>{};
    errors.forEach((key, value) {
      if (key is! String) return;
      if (value is List) {
        result[key] = value.map((e) => e.toString()).toList();
      } else if (value is String) {
        result[key] = [value];
      }
    });
    return result;
  }
}
