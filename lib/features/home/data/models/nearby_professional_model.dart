import '../../../../core/config/api_config.dart';
import 'category_model.dart';
import 'governorate_model.dart';

/// Mirrors one entry in `GET /home.nearby_professionals` and
/// `GET /professionals/nearby`.
class NearbyProfessionalModel {
  final int id;
  final ProfessionalUser user;
  final CategoryModel? category;
  final CategoryModel? subcategory;
  final String? customCategory;
  final String? bioAr;
  final String? bioEn;
  final int? experienceYears;
  final String? specializationAr;
  final String? specializationEn;
  final WorkLocation? workLocation;
  final double? distanceKm;
  final bool isAvailable;
  final bool isMobile;
  final double avgRating;
  final int totalRatings;
  final int completedOrders;
  final String? approvalStatus;
  final List<String> galleryPreview;
  final List<ReviewPreview> reviewsPreview;

  const NearbyProfessionalModel({
    required this.id,
    required this.user,
    this.category,
    this.subcategory,
    this.customCategory,
    this.bioAr,
    this.bioEn,
    this.experienceYears,
    this.specializationAr,
    this.specializationEn,
    this.workLocation,
    this.distanceKm,
    this.isAvailable = false,
    this.isMobile = false,
    this.avgRating = 0,
    this.totalRatings = 0,
    this.completedOrders = 0,
    this.approvalStatus,
    this.galleryPreview = const [],
    this.reviewsPreview = const [],
  });

  String? bio(String languageCode) =>
      languageCode == 'ar' ? bioAr : bioEn;

  String? specialization(String languageCode) =>
      languageCode == 'ar' ? specializationAr : specializationEn;

  /// Short descriptor used under the professional's name. Prefers the
  /// subcategory name, then specialization, then category name.
  String specialtyLabel(String languageCode) {
    final sub = subcategory?.name(languageCode);
    if (sub != null && sub.isNotEmpty) return sub;
    final spec = specialization(languageCode);
    if (spec != null && spec.isNotEmpty) return spec;
    return category?.name(languageCode) ?? '';
  }

  factory NearbyProfessionalModel.fromJson(Map<String, dynamic> json) {
    final categoryJson = json['category'];
    final subcategoryJson = json['subcategory'];
    final workLocationJson = json['work_location'];
    final galleryJson = json['gallery_preview'];
    final reviewsJson = json['reviews_preview'];

    final gallery = <String>[];
    if (galleryJson is List) {
      for (final item in galleryJson) {
        if (item is String) gallery.add(item);
      }
    }

    final reviews = <ReviewPreview>[];
    if (reviewsJson is List) {
      for (final item in reviewsJson) {
        if (item is Map<String, dynamic>) {
          reviews.add(ReviewPreview.fromJson(item));
        }
      }
    }

    return NearbyProfessionalModel(
      id: _asInt(json['id']) ?? 0,
      user: ProfessionalUser.fromJson(
        json['user'] is Map<String, dynamic>
            ? json['user'] as Map<String, dynamic>
            : const <String, dynamic>{},
      ),
      category: categoryJson is Map<String, dynamic>
          ? CategoryModel.fromJson(categoryJson)
          : null,
      subcategory: subcategoryJson is Map<String, dynamic>
          ? CategoryModel.fromJson(subcategoryJson)
          : null,
      customCategory: json['custom_category'] as String?,
      bioAr: json['bio_ar'] as String?,
      bioEn: json['bio_en'] as String?,
      experienceYears: _asInt(json['experience_years']),
      specializationAr: json['specialization_ar'] as String?,
      specializationEn: json['specialization_en'] as String?,
      workLocation: workLocationJson is Map<String, dynamic>
          ? WorkLocation.fromJson(workLocationJson)
          : null,
      distanceKm: _asDouble(json['distance_km']),
      isAvailable: json['is_available'] as bool? ?? false,
      isMobile: json['is_mobile'] as bool? ?? false,
      avgRating: _asDouble(json['avg_rating']) ?? 0,
      totalRatings: _asInt(json['total_ratings']) ?? 0,
      completedOrders: _asInt(json['completed_orders']) ?? 0,
      approvalStatus: json['approval_status'] as String?,
      galleryPreview: gallery,
      reviewsPreview: reviews,
    );
  }
}

/// Trimmed review used in the `reviews_preview` array returned by
/// `GET /professionals/{id}`. The full list endpoint
/// (`/professionals/{id}/reviews`) is paginated and returns the same
/// shape.
class ReviewPreview {
  final int id;
  final int rating;
  final String? comment;
  final DateTime? createdAt;
  final ProfessionalUser? reviewer;

  const ReviewPreview({
    required this.id,
    required this.rating,
    this.comment,
    this.createdAt,
    this.reviewer,
  });

  factory ReviewPreview.fromJson(Map<String, dynamic> json) {
    final reviewerJson = json['reviewer'];
    return ReviewPreview(
      id: _asInt(json['id']) ?? 0,
      rating: _asInt(json['rating']) ?? 0,
      comment: json['comment'] as String?,
      createdAt: _asDateTime(json['created_at']),
      reviewer: reviewerJson is Map<String, dynamic>
          ? ProfessionalUser.fromJson(reviewerJson)
          : null,
    );
  }
}

DateTime? _asDateTime(dynamic value) {
  if (value is String) return DateTime.tryParse(value);
  return null;
}

class ProfessionalUser {
  final int id;
  final String? uuid;
  final String fullName;
  final String? avatarPath;
  final bool isOnline;

  const ProfessionalUser({
    required this.id,
    this.uuid,
    required this.fullName,
    this.avatarPath,
    this.isOnline = false,
  });

  String get avatarUrl => ApiConfig.imageUrl(avatarPath);

  factory ProfessionalUser.fromJson(Map<String, dynamic> json) {
    return ProfessionalUser(
      id: _asInt(json['id']) ?? 0,
      uuid: json['uuid'] as String?,
      fullName: json['full_name'] as String? ?? '',
      avatarPath: json['avatar_url'] as String?,
      isOnline: json['is_online'] as bool? ?? false,
    );
  }
}

class WorkLocation {
  final double? latitude;
  final double? longitude;
  final String? address;
  final GovernorateModel? governorate;

  const WorkLocation({
    this.latitude,
    this.longitude,
    this.address,
    this.governorate,
  });

  factory WorkLocation.fromJson(Map<String, dynamic> json) {
    final govJson = json['governorate'];
    return WorkLocation(
      latitude: _asDouble(json['latitude']),
      longitude: _asDouble(json['longitude']),
      address: json['address'] as String?,
      governorate: govJson is Map<String, dynamic>
          ? GovernorateModel.fromJson(govJson)
          : null,
    );
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

double? _asDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}
