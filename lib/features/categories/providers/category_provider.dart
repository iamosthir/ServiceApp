import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/category_repository.dart';
import '../data/models/category_model.dart';

/// `GET /categories` — root categories list, cached for the life of the
/// page. Pull-to-refresh on the categories tab invalidates this provider.
final categoriesListProvider =
    FutureProvider<List<CategoryModel>>((ref) async {
  final repo = ref.watch(categoryRepositoryProvider);
  final result = await repo.fetchAll();
  return result.when(
    success: (data) => data,
    failure: (e) => throw e,
  );
});

/// `GET /categories/{slug}` — full category with children. Used by the
/// subcategory list screen for both header info and the children grid,
/// and by the professionals list screen to translate a slug to an id
/// before hitting `/professionals?category_id=...`.
final categoryDetailProvider =
    FutureProvider.family<CategoryDetail, String>((ref, slug) async {
  final repo = ref.watch(categoryRepositoryProvider);
  final result = await repo.fetchDetail(slug);
  return result.when(
    success: (data) => data,
    failure: (e) => throw e,
  );
});
