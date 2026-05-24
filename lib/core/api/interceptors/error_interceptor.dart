import 'package:dio/dio.dart';

import '../../errors/error_handler.dart';

/// Funnels every Dio failure through [ErrorHandler] so the rest of the
/// app sees a typed [AppException] instead of a raw [DioException].
///
/// The 401 unauthorised flow (clear token + redirect to login) lives
/// in a dedicated [UnauthorizedInterceptor] so this one stays a pure
/// transformer.
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final appException = ErrorHandler.handle(err, err.stackTrace);
    handler.next(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: appException,
        stackTrace: err.stackTrace,
        message: appException.message,
      ),
    );
  }
}
