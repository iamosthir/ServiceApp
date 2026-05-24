import 'package:dio/dio.dart';

import '../../auth/token_storage.dart';

/// Attaches `Authorization: Bearer <token>` to every outgoing request
/// when a token is present in secure storage. The interceptor reads
/// from [TokenStorage] on each request rather than caching, so that
/// logout/login flows take effect immediately without restarting Dio.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._storage);

  final TokenStorage _storage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra['skipAuth'] == true) {
      return handler.next(options);
    }
    final token = await _storage.readToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}
