import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Debug-only request/response logger. We don't use the canned
/// `LogInterceptor` from Dio because it dumps full bodies to print()
/// which is noisy in CI and obscures structured logs. This one routes
/// to `dart:developer` so DevTools can fold each entry, and it never
/// runs in release builds.
class LoggingInterceptor extends Interceptor {
  static const String _name = 'HirfliAPI';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      developer.log(
        '→ ${options.method} ${options.uri}',
        name: _name,
      );
      if (options.queryParameters.isNotEmpty) {
        developer.log('  query: ${options.queryParameters}', name: _name);
      }
      if (options.data != null && options.data is! FormData) {
        developer.log('  body: ${options.data}', name: _name);
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      developer.log(
        '← ${response.statusCode} ${response.requestOptions.method} '
        '${response.requestOptions.uri}',
        name: _name,
      );
      developer.log('  response: ${response.data}', name: _name);
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      developer.log(
        '✗ ${err.response?.statusCode ?? '-'} '
        '${err.requestOptions.method} ${err.requestOptions.uri}  '
        '(${err.type.name})',
        name: _name,
        error: err.message,
      );
      if (err.response?.data != null) {
        developer.log('  response: ${err.response?.data}', name: _name);
      }
    }
    handler.next(err);
  }
}
