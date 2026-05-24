import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/base_repository.dart';
import '../../../core/models/api_response.dart';
import '../../../core/models/paginated_response.dart';
import 'models/professional_model.dart';

/// Repository for the `Professionals` folder of the Hirfli API
/// collection. All list endpoints return a Laravel paginator wrapped in
/// `{ professionals: [...], meta: { current_page, last_page, per_page,
/// total } }`, which we normalise into [PaginatedResponse] so the UI can
/// reuse the standard infinite-scroll plumbing.
class ProfessionalRepository extends BaseRepository {
  ProfessionalRepository(super.dio);

  /// `GET /professionals/{id}` — full professional profile including
  /// user, category, subcategory, bio, work location, ratings, gallery.
  Future<Result<ProfessionalModel>> detail(String id) {
    return get<ProfessionalModel>(
      ApiEndpoints.professionals.detail(id),
      mapper: (json) =>
          ProfessionalModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `GET /professionals` — flexible search/filter endpoint. Every
  /// argument is optional; pass only the params the user has set so the
  /// backend can apply its own defaults.
  Future<Result<PaginatedResponse<ProfessionalModel>>> list({
    int? categoryId,
    int? subcategoryId,
    int? governorateId,
    int? minRating,
    bool? isAvailable,
    bool? isMobile,
    String? sortBy,
    double? lat,
    double? lng,
    double? radius,
    int perPage = 15,
    int page = 1,
    String? q,
  }) {
    return get<PaginatedResponse<ProfessionalModel>>(
      ApiEndpoints.professionals.list,
      queryParameters: {
        'category_id': ?categoryId,
        'subcategory_id': ?subcategoryId,
        'governorate_id': ?governorateId,
        'min_rating': ?minRating,
        'is_available': ?isAvailable,
        'is_mobile': ?isMobile,
        'sort_by': ?sortBy,
        'lat': ?lat,
        'lng': ?lng,
        'radius': ?radius,
        if (q != null && q.isNotEmpty) 'q': q,
        'per_page': perPage,
        'page': page,
      },
      mapper: _paginatorMapper,
    );
  }

  /// `GET /professionals/nearby` — radius-filtered list keyed on
  /// `(lat, lng)`. Each item carries a `distance_km` the regular list
  /// endpoint omits.
  Future<Result<PaginatedResponse<ProfessionalModel>>> nearby({
    required double lat,
    required double lng,
    double radius = 25,
    int? categoryId,
    bool? isAvailable,
    int perPage = 15,
    int page = 1,
  }) {
    return get<PaginatedResponse<ProfessionalModel>>(
      ApiEndpoints.professionals.nearby,
      queryParameters: {
        'lat': lat,
        'lng': lng,
        'radius': radius,
        'category_id': ?categoryId,
        'is_available': ?isAvailable,
        'per_page': perPage,
        'page': page,
      },
      mapper: _paginatorMapper,
    );
  }

  /// `GET /categories/{slug}/professionals` — convenience endpoint when
  /// you already have the slug and don't need filters. Useful for the
  /// "top rated in this category" rail on the subcategory screen.
  Future<Result<PaginatedResponse<ProfessionalModel>>> byCategorySlug({
    required String slug,
    int perPage = 15,
    int page = 1,
  }) {
    return get<PaginatedResponse<ProfessionalModel>>(
      ApiEndpoints.categories.professionals(slug),
      queryParameters: {
        'per_page': perPage,
        'page': page,
      },
      mapper: _paginatorMapper,
    );
  }
}

/// Shared paginator unwrap. The endpoints nest the list under
/// `professionals` instead of the standard `data` key, so we rewrap
/// before handing off to [PaginatedResponse.fromJson].
PaginatedResponse<ProfessionalModel> _paginatorMapper(dynamic json) {
  if (json is Map<String, dynamic>) {
    final wrapped = <String, dynamic>{
      'data': json['professionals'] ?? const <dynamic>[],
      'meta': json['meta'] ?? const <String, dynamic>{},
    };
    return PaginatedResponse<ProfessionalModel>.fromJson(
      wrapped,
      ProfessionalModel.fromJson,
    );
  }
  return const PaginatedResponse<ProfessionalModel>(
    data: <ProfessionalModel>[],
    meta: PaginationMeta(
      currentPage: 1,
      lastPage: 1,
      perPage: 0,
      total: 0,
      from: 0,
      to: 0,
    ),
  );
}

final professionalRepositoryProvider = Provider<ProfessionalRepository>((ref) {
  return ProfessionalRepository(ref.watch(dioProvider));
});
