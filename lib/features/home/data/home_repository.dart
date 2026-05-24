import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/base_repository.dart';
import '../../../core/models/api_response.dart';
import 'models/banner_model.dart';
import 'models/governorate_model.dart';
import 'models/home_feed.dart';
import 'models/nearby_professional_model.dart';

/// Repository for the `Home & Public` folder of the Hirfli API
/// collection, plus the nearby-professionals lookup from the
/// `Professionals` folder. Every method returns a [Result] so the
/// provider layer can pattern-match on success / failure without
/// leaking Dio details to the UI.
class HomeRepository extends BaseRepository {
  HomeRepository(super.dio);

  /// `GET /home` — single call that returns banners, featured categories,
  /// and nearby professionals in one payload. Any of the inner lists may
  /// come back empty depending on backend state.
  Future<Result<HomeFeed>> fetchHome() {
    return get<HomeFeed>(
      ApiEndpoints.home.index,
      mapper: (json) => HomeFeed.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `GET /banners` — fallback for when `/home` returns an empty banner
  /// list. The backend serves this list to anonymous clients too so it
  /// is safe to retry without a token.
  Future<Result<List<BannerModel>>> fetchBanners() {
    return get<List<BannerModel>>(
      ApiEndpoints.home.banners,
      mapper: (json) => _mapList(json, BannerModel.fromJson),
    );
  }

  /// `GET /governorates` — static list of Iraqi governorates used to
  /// populate the location chips on the home screen.
  Future<Result<List<GovernorateModel>>> fetchGovernorates() {
    return get<List<GovernorateModel>>(
      ApiEndpoints.home.governorates,
      mapper: (json) => _mapList(json, GovernorateModel.fromJson),
    );
  }

  /// `GET /professionals/nearby` — returns professionals within [radius]
  /// kilometers of the given point. Used when the user changes their
  /// selected governorate on the home screen.
  Future<Result<List<NearbyProfessionalModel>>> fetchNearbyProfessionals({
    required double lat,
    required double lng,
    double radius = 25,
    int? categoryId,
    bool? isAvailable,
    int perPage = 15,
  }) {
    return get<List<NearbyProfessionalModel>>(
      ApiEndpoints.professionals.nearby,
      queryParameters: {
        'lat': lat,
        'lng': lng,
        'radius': radius,
        'category_id': ?categoryId,
        'is_available': ?isAvailable,
        'per_page': perPage,
      },
      mapper: (json) {
        // Endpoint wraps the list under `professionals` and attaches a
        // meta block alongside. BaseRepository already unwrapped `data`,
        // so here we're looking at `{ professionals: [...], meta: {...} }`.
        if (json is Map<String, dynamic>) {
          return _mapList(json['professionals'], NearbyProfessionalModel.fromJson);
        }
        return _mapList(json, NearbyProfessionalModel.fromJson);
      },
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

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository(ref.watch(dioProvider));
});
