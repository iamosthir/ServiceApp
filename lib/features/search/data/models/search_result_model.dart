import '../../../home/data/models/nearby_professional_model.dart';
import '../../../marketplace/data/models/product_model.dart';
import '../../../marketplace/data/models/store_model.dart';
import '../../../skill_showcase/data/models/skill_showcase_model.dart';

/// Aggregated search response from `GET /search`.
///
/// The API returns results grouped by type:
/// ```json
/// {
///   "query": "a",
///   "type": "all",
///   "results": {
///     "professionals": [...],
///     "stores": [...],
///     "products": [...],
///     "skills": [...]
///   }
/// }
/// ```
class SearchResponse {
  final String query;
  final String type;
  final List<NearbyProfessionalModel> professionals;
  final List<StoreModel> stores;
  final List<ProductModel> products;
  final List<SkillShowcaseModel> skills;

  const SearchResponse({
    required this.query,
    required this.type,
    this.professionals = const [],
    this.stores = const [],
    this.products = const [],
    this.skills = const [],
  });

  bool get isEmpty =>
      professionals.isEmpty &&
      stores.isEmpty &&
      products.isEmpty &&
      skills.isEmpty;

  int get totalCount =>
      professionals.length + stores.length + products.length + skills.length;

  factory SearchResponse.fromJson(Map<String, dynamic> json) {
    final results = json['results'] is Map<String, dynamic>
        ? json['results'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return SearchResponse(
      query: json['query'] as String? ?? '',
      type: json['type'] as String? ?? 'all',
      professionals: _parseList(
        results['professionals'],
        NearbyProfessionalModel.fromJson,
      ),
      stores: _parseList(results['stores'], StoreModel.fromJson),
      products: _parseList(results['products'], ProductModel.fromJson),
      skills: _parseList(results['skills'], SkillShowcaseModel.fromJson),
    );
  }
}

List<T> _parseList<T>(
  dynamic raw,
  T Function(Map<String, dynamic>) mapper,
) {
  if (raw is! List) return const [];
  return raw.whereType<Map<String, dynamic>>().map(mapper).toList();
}
