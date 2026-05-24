/// Laravel-style pagination meta block returned alongside list endpoints.
class PaginationMeta {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final int from;
  final int to;

  const PaginationMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.from,
    required this.to,
  });

  bool get hasNextPage => currentPage < lastPage;

  int get nextPage => currentPage + 1;

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      currentPage: _asInt(json['current_page']) ?? 1,
      lastPage: _asInt(json['last_page']) ?? 1,
      perPage: _asInt(json['per_page']) ?? 0,
      total: _asInt(json['total']) ?? 0,
      from: _asInt(json['from']) ?? 0,
      to: _asInt(json['to']) ?? 0,
    );
  }
}

/// Generic paginated payload. `T` is the per-item model produced by
/// [itemMapper] in [PaginatedResponse.fromJson].
class PaginatedResponse<T> {
  final List<T> data;
  final PaginationMeta meta;

  const PaginatedResponse({required this.data, required this.meta});

  bool get isEmpty => data.isEmpty;
  bool get hasNextPage => meta.hasNextPage;

  /// Builds a paginated response from either of the two shapes Laravel
  /// commonly emits:
  ///
  ///   1. `{ data: [...], meta: { current_page, ... } }` — when the
  ///      controller wraps the paginator in an API resource.
  ///   2. `{ data: [...], current_page, last_page, ... }` — when the
  ///      paginator is returned directly via `->paginate()`.
  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> item) itemMapper,
  ) {
    final rawList = json['data'];
    final items = <T>[];
    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) items.add(itemMapper(item));
      }
    }

    final metaJson = json['meta'] is Map<String, dynamic>
        ? json['meta'] as Map<String, dynamic>
        : json;

    return PaginatedResponse<T>(
      data: items,
      meta: PaginationMeta.fromJson(metaJson),
    );
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
