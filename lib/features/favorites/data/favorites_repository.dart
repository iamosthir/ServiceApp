import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/base_repository.dart';
import '../../../core/models/api_response.dart';
import '../../../core/models/paginated_response.dart';

/// Polymorphic favorite types supported by the API.
enum FavorableType {
  professionalProfile('professional_profile'),
  store('store'),
  skillShowcase('skill_showcase');

  const FavorableType(this.apiValue);
  final String apiValue;

  static FavorableType? fromApi(String? value) {
    for (final t in values) {
      if (t.apiValue == value) return t;
    }
    return null;
  }
}

/// A single favorite entry returned by the API.
class FavoriteModel {
  final int id;
  final FavorableType? favorableType;
  final int favorableId;
  final Map<String, dynamic> favorable;
  final DateTime? createdAt;

  const FavoriteModel({
    required this.id,
    this.favorableType,
    required this.favorableId,
    required this.favorable,
    this.createdAt,
  });

  factory FavoriteModel.fromJson(Map<String, dynamic> json) {
    return FavoriteModel(
      id: json['id'] as int,
      favorableType: FavorableType.fromApi(json['favorable_type'] as String?),
      favorableId: json['favorable_id'] as int? ?? 0,
      favorable: json['favorable'] is Map<String, dynamic>
          ? json['favorable'] as Map<String, dynamic>
          : const {},
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  /// Bilingual name extraction from the polymorphic favorable.
  String name(String languageCode) {
    if (languageCode == 'ar') {
      return favorable['name_ar'] as String? ??
          favorable['specialization_ar'] as String? ??
          favorable['title_ar'] as String? ??
          '';
    }
    return favorable['name_en'] as String? ??
        favorable['specialization_en'] as String? ??
        favorable['title_en'] as String? ??
        '';
  }

  double get avgRating =>
      (favorable['avg_rating'] as num?)?.toDouble() ?? 0.0;

  int get totalRatings => favorable['total_ratings'] as int? ?? 0;
}

/// Custom response for favorites since the API wraps data in
/// `{ favorites: [...], meta: {...} }`.
class FavoritesResponse {
  final List<FavoriteModel> favorites;
  final PaginationMeta meta;

  const FavoritesResponse({
    required this.favorites,
    required this.meta,
  });
}

class FavoritesRepository extends BaseRepository {
  FavoritesRepository(super.dio);

  /// `GET /favorites` — paginated favorites list.
  /// Optional [type] filter: `professional_profile`, `store`, `skill_showcase`.
  Future<Result<FavoritesResponse>> listFavorites({
    FavorableType? type,
    int page = 1,
    int perPage = 20,
  }) {
    return get<FavoritesResponse>(
      ApiEndpoints.favorites.list,
      queryParameters: {
        if (type != null) 'type': type.apiValue,
        'page': page,
        'per_page': perPage,
      },
      mapper: (json) {
        final map = json as Map<String, dynamic>;
        final rawList = map['favorites'] as List? ?? [];
        final items = rawList
            .whereType<Map<String, dynamic>>()
            .map(FavoriteModel.fromJson)
            .toList();

        final metaJson = map['meta'] is Map<String, dynamic>
            ? map['meta'] as Map<String, dynamic>
            : map;

        return FavoritesResponse(
          favorites: items,
          meta: PaginationMeta.fromJson(metaJson),
        );
      },
    );
  }

  /// `POST /favorites` — add an item to favorites.
  Future<Result<FavoriteModel>> addFavorite({
    required FavorableType favorableType,
    required int favorableId,
  }) {
    return post<FavoriteModel>(
      ApiEndpoints.favorites.add,
      data: {
        'favorable_type': favorableType.apiValue,
        'favorable_id': favorableId,
      },
      mapper: (json) => FavoriteModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `DELETE /favorites/{id}` — remove from favorites.
  Future<Result<void>> removeFavorite(int id) {
    return delete<void>(
      ApiEndpoints.favorites.remove(id.toString()),
      mapper: (_) {},
    );
  }
}

final favoritesRepositoryProvider = Provider<FavoritesRepository>((ref) {
  return FavoritesRepository(ref.watch(dioProvider));
});
