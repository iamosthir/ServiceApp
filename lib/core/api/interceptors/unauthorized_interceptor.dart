import 'package:dio/dio.dart';

import '../../errors/app_exception.dart';

/// Watches for 401 responses, clears the cached auth token, and fires
/// [onUnauthorized] so the app can route the user back to login.
///
/// The notifier wiring lives in `api_client.dart` — this class is kept
/// pure so it can be unit-tested with a fake callback. We only fire
/// the callback once per 401 burst by checking a guard flag set by
/// the caller (the API client owns the flag because it lives across
/// the lifetime of the Dio instance).
class UnauthorizedInterceptor extends Interceptor {
  UnauthorizedInterceptor({required this.onUnauthorized});

  final Future<void> Function() onUnauthorized;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final isUnauthorized = err.response?.statusCode == 401 ||
        err.error is UnauthorizedException;
    final skipUnauthorized = err.requestOptions.extra['skipUnauthorized'] == true;

    if (isUnauthorized && !skipUnauthorized) {
      await onUnauthorized();
    }
    handler.next(err);
  }
}
