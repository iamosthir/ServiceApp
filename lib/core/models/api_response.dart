/// Mirror of the standard Hirfli API envelope:
///
/// ```json
/// {
///   "success": true,
///   "message": "...",
///   "data": { ... },
///   "errors": { ... }
/// }
/// ```
///
/// Use [ApiResponse.fromJson] when you need access to the envelope —
/// most repository code unwraps directly to the typed `data` payload
/// via [BaseRepository._unwrap] instead.
class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;
  final Map<String, dynamic>? errors;

  const ApiResponse({
    required this.success,
    this.message,
    this.data,
    this.errors,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json)? mapper,
  ) {
    return ApiResponse<T>(
      success: json['success'] as bool? ?? json['status'] == 'success',
      message: json['message'] as String?,
      data: mapper != null && json['data'] != null
          ? mapper(json['data'])
          : json['data'] as T?,
      errors: json['errors'] is Map<String, dynamic>
          ? json['errors'] as Map<String, dynamic>
          : null,
    );
  }
}

/// Tagged union for every API call that can fail. Repositories return
/// `Future<Result<T>>` so callers handle success and failure explicitly
/// without try/catch noise.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  T? get dataOrNull => switch (this) {
        Success<T>(:final data) => data,
        Failure<T>() => null,
      };

  R when<R>({
    required R Function(T data) success,
    required R Function(Object error) failure,
  }) {
    return switch (this) {
      Success<T>(:final data) => success(data),
      Failure<T>(:final error) => failure(error),
    };
  }
}

class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

class Failure<T> extends Result<T> {
  /// Always an [AppException] from `core/errors/`. Typed as [Object]
  /// here to keep [Result] free of an import cycle with the error
  /// layer — call sites pattern-match on the concrete exception type.
  final Object error;
  const Failure(this.error);
}
