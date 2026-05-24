import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/base_repository.dart';
import '../../../core/models/api_response.dart';
import 'models/search_result_model.dart';

class SearchRepository extends BaseRepository {
  SearchRepository(super.dio);

  /// `GET /search` — global search across professionals, stores, products,
  /// and skill showcases.
  ///
  /// [query] is required (min 1 char).
  /// [type] can be: `all`, `professionals`, `stores`, `products`, `skills`.
  /// [categoryId] optionally filters results to a specific category.
  /// [limit] controls results per type (1-50, default 20).
  Future<Result<SearchResponse>> search({
    required String query,
    String type = 'all',
    int? categoryId,
    int limit = 20,
  }) {
    return get<SearchResponse>(
      ApiEndpoints.search.global,
      queryParameters: {
        'q': query,
        'type': type,
        if (categoryId != null) 'category_id': categoryId,
        'limit': limit,
      },
      mapper: (json) =>
          SearchResponse.fromJson(json as Map<String, dynamic>),
    );
  }
}

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepository(ref.watch(dioProvider));
});
