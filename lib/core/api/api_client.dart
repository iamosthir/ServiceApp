import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_state.dart';
import '../auth/token_storage.dart';
import '../config/api_config.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/error_interceptor.dart';
import 'interceptors/logging_interceptor.dart';
import 'interceptors/unauthorized_interceptor.dart';

/// Thin wrapper around a configured [Dio] instance.
///
/// The client is created once via Riverpod and shared across every
/// repository in the app. Interceptor order matters:
///
///   1. [AuthInterceptor]         attaches the bearer token
///   2. [LoggingInterceptor]      logs in debug mode
///   3. [UnauthorizedInterceptor] handles 401 → clear session
///   4. [ErrorInterceptor]        maps DioException → AppException
///
/// 401 handling and error mapping run *after* logging so the log line
/// reflects the raw transport state, not the post-mapping exception.
class ApiClient {
  ApiClient._(this.dio);

  final Dio dio;

  factory ApiClient.create({
    required TokenStorage tokenStorage,
    required Future<void> Function() onUnauthorized,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        sendTimeout: ApiConfig.sendTimeout,
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        // Let any non-2xx fall through to the error interceptor.
        validateStatus: (status) => status != null && status >= 200 && status < 300,
        responseType: ResponseType.json,
      ),
    );

    dio.interceptors.addAll([
      AuthInterceptor(tokenStorage),
      LoggingInterceptor(),
      UnauthorizedInterceptor(onUnauthorized: onUnauthorized),
      ErrorInterceptor(),
    ]);

    return ApiClient._(dio);
  }
}

/// Riverpod provider for the singleton API client.
///
/// We watch [authStateProvider] for the notifier reference (not the
/// state) so [ApiClient] doesn't rebuild on every login/logout. The
/// 401 callback closes over the notifier and clears auth state when
/// the backend rejects the token.
final apiClientProvider = Provider<ApiClient>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  return ApiClient.create(
    tokenStorage: tokenStorage,
    onUnauthorized: () async {
      // Only fire if currently authenticated — prevents double-clearing
      // when multiple in-flight requests all return 401.
      final auth = ref.read(authStateProvider);
      if (!auth.isAuthenticated) return;
      await ref.read(authStateProvider.notifier).clear();
      // The router redirect will push to login. The snackbar is shown
      // by the router's redirect callback via the navigator context.
      ref.read(sessionExpiredFlagProvider.notifier).state = true;
    },
  );
});

/// One-shot flag set when a 401 forces logout. The login screen (or the
/// app overlay) reads and clears it to show a "Session expired" snackbar
/// exactly once.
final sessionExpiredFlagProvider = StateProvider<bool>((ref) => false);

/// Convenience provider that exposes the underlying [Dio] for code
/// that does not need the [ApiClient] wrapper directly.
final dioProvider = Provider<Dio>(
  (ref) => ref.watch(apiClientProvider).dio,
);
