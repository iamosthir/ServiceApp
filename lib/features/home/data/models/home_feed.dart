import 'banner_model.dart';
import 'category_model.dart';
import 'nearby_professional_model.dart';

/// Top-level payload returned by `GET /home`. All three lists are
/// optional — the backend may return empty arrays when it has no data
/// to serve (e.g. no banners configured, or user has no location set).
class HomeFeed {
  final List<BannerModel> banners;
  final List<CategoryModel> featuredCategories;
  final List<NearbyProfessionalModel> nearbyProfessionals;

  const HomeFeed({
    this.banners = const [],
    this.featuredCategories = const [],
    this.nearbyProfessionals = const [],
  });

  HomeFeed copyWith({
    List<BannerModel>? banners,
    List<CategoryModel>? featuredCategories,
    List<NearbyProfessionalModel>? nearbyProfessionals,
  }) {
    return HomeFeed(
      banners: banners ?? this.banners,
      featuredCategories: featuredCategories ?? this.featuredCategories,
      nearbyProfessionals: nearbyProfessionals ?? this.nearbyProfessionals,
    );
  }

  factory HomeFeed.fromJson(Map<String, dynamic> json) {
    return HomeFeed(
      banners: _list(json['banners'], BannerModel.fromJson),
      featuredCategories:
          _list(json['featured_categories'], CategoryModel.fromJson),
      nearbyProfessionals:
          _list(json['nearby_professionals'], NearbyProfessionalModel.fromJson),
    );
  }
}

List<T> _list<T>(dynamic raw, T Function(Map<String, dynamic>) mapper) {
  if (raw is! List) return const [];
  final out = <T>[];
  for (final item in raw) {
    if (item is Map<String, dynamic>) out.add(mapper(item));
  }
  return out;
}
