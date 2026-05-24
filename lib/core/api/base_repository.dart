import 'package:dio/dio.dart';

import '../errors/app_exception.dart';
import '../errors/error_handler.dart';
import '../models/api_response.dart';

/// Generic JSON → model decoder. The `T Function(dynamic)` shape lets
/// callers pass `(json) => User.fromJson(json as Map<String, dynamic>)`
/// without each repository defining its own typedef.
typedef JsonMapper<T> = T Function(dynamic json);

/// Shared HTTP plumbing for every repository.
///
/// Concrete repositories take a [Dio] in their constructor (provided
/// via Riverpod from [dioProvider]) and call the helpers on this base
/// class. Each helper:
///
///   1. Issues the request through Dio.
///   2. Catches any [DioException] (already mapped to [AppException]
///      by [ErrorInterceptor]) and wraps it in [Failure].
///   3. Unwraps the standard `{ success, data, message }` envelope so
///      [mapper] receives the inner payload directly.
///
/// The result type is [Result<T>] from `core/models/api_response.dart`.
abstract class BaseRepository {
  BaseRepository(this.dio);

  final Dio dio;

  Future<Result<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    JsonMapper<T>? mapper,
  }) {
    return _safeCall<T>(
      () => dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: options,
      ),
      mapper,
    );
  }

  Future<Result<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    JsonMapper<T>? mapper,
  }) {
    return _safeCall<T>(
      () => dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
      mapper,
    );
  }

  Future<Result<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    JsonMapper<T>? mapper,
  }) {
    return _safeCall<T>(
      () => dio.put<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
      mapper,
    );
  }

  Future<Result<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    JsonMapper<T>? mapper,
  }) {
    return _safeCall<T>(
      () => dio.patch<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
      mapper,
    );
  }

  Future<Result<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    JsonMapper<T>? mapper,
  }) {
    return _safeCall<T>(
      () => dio.delete<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
      mapper,
    );
  }

  /// Multipart upload helper. [files] keys are the form field names
  /// the backend expects; values are absolute file paths on disk.
  /// Extra string fields go in [fields].
  Future<Result<T>> upload<T>(
    String path, {
    required Map<String, String> files,
    Map<String, dynamic> fields = const {},
    void Function(int sent, int total)? onSendProgress,
    JsonMapper<T>? mapper,
  }) async {
    final formData = FormData();
    fields.forEach((key, value) {
      formData.fields.add(MapEntry(key, value.toString()));
    });
    for (final entry in files.entries) {
      formData.files.add(
        MapEntry(
          entry.key,
          await MultipartFile.fromFile(entry.value),
        ),
      );
    }

    return _safeCall<T>(
      () => dio.post<dynamic>(
        path,
        data: formData,
        onSendProgress: onSendProgress,
        options: Options(contentType: 'multipart/form-data'),
      ),
      mapper,
    );
  }

  /// Runs [request], unwraps the response body with [_unwrap], and
  /// converts every failure into a [Failure]. Repository code never
  /// needs its own try/catch.
  Future<Result<T>> _safeCall<T>(
    Future<Response<dynamic>> Function() request,
    JsonMapper<T>? mapper,
  ) async {
    try {
      final response = await request();
      final data = _unwrap(response.data);
      if (mapper != null) {
        return Success<T>(mapper(data));
      }
      return Success<T>(data as T);
    } on DioException catch (e, st) {
      // ErrorInterceptor has already attached an AppException to e.error.
      final appException = e.error is AppException
          ? e.error as AppException
          : ErrorHandler.handle(e, st);
      return Failure<T>(appException);
    } catch (e, st) {
      return Failure<T>(ErrorHandler.handle(e, st));
    }
  }

  /// Strips the `{ success, message, data, errors }` envelope when
  /// present and returns the inner `data` payload. If the response is
  /// already a bare object/list (e.g. some Laravel resource collections
  /// return the array directly), returns it unchanged.
  dynamic _unwrap(dynamic body) {
    if (body is Map<String, dynamic> && body.containsKey('data')) {
      return body['data'];
    }
    return body;
  }
}
