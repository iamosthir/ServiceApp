import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/base_repository.dart';
import '../../../core/models/api_response.dart';
import 'models/category_model.dart';

/// Repository for the `Categories` folder of the Hirfli API collection.
/// Returns [Result] envelopes so providers can pattern-match without
/// touching Dio types.
class CategoryRepository extends BaseRepository {
  CategoryRepository(super.dio);

  /// `GET /categories` — flat list of root categories (parent_id = null).
  /// Each entry includes `children_count` so the UI can show the number
  /// of subcategories without an extra fetch.
  Future<Result<List<CategoryModel>>> fetchAll() {
    return get<List<CategoryModel>>(
      ApiEndpoints.categories.list,
      mapper: (json) => _mapList(json, CategoryModel.fromJson),
    );
  }

  /// `GET /categories/{slug}` — single category with its `children`
  /// array (subcategories) inlined.
  Future<Result<CategoryDetail>> fetchDetail(String slug) {
    return get<CategoryDetail>(
      ApiEndpoints.categories.detail(slug),
      mapper: (json) => CategoryDetail.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `GET /categories/{slug}/subcategories` — children only, used when
  /// the caller doesn't need the parent metadata.
  Future<Result<List<CategoryModel>>> fetchSubcategories(String slug) {
    return get<List<CategoryModel>>(
      ApiEndpoints.categories.subcategories(slug),
      mapper: (json) => _mapList(json, CategoryModel.fromJson),
    );
  }
}

List<T> _mapList<T>(dynamic raw, T Function(Map<String, dynamic>) mapper) {
  if (raw is! List) return const [];
  final out = <T>[];
  for (final item in raw) {
    if (item is Map<String, dynamic>) out.add(mapper(item));
  }
  return out;
}

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.watch(dioProvider));
});
