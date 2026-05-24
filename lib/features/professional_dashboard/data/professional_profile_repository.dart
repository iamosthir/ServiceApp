import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/base_repository.dart';
import '../../../core/models/api_response.dart';
import 'professional_profile_model.dart';

/// Repository for the "Professional Registration" folder of the
/// Hirfli API v1 Postman collection.
class ProfessionalProfileRepository extends BaseRepository {
  ProfessionalProfileRepository(super.dio);

  /// `POST /professional/register` — submit a professional registration.
  Future<Result<ProfessionalProfile>> register({
    required int categoryId,
    required int subcategoryId,
    String? customCategory,
    String? bioAr,
    String? bioEn,
    required int experienceYears,
    String? specializationAr,
    String? specializationEn,
    required double workLatitude,
    required double workLongitude,
    required String workAddress,
    required int governorateId,
    bool isMobile = true,
  }) {
    return post<ProfessionalProfile>(
      ApiEndpoints.professionals.registerAsProfessional,
      data: {
        'category_id': categoryId,
        'subcategory_id': subcategoryId,
        if (customCategory != null) 'custom_category': customCategory,
        if (bioAr != null) 'bio_ar': bioAr,
        if (bioEn != null) 'bio_en': bioEn,
        'experience_years': experienceYears,
        if (specializationAr != null) 'specialization_ar': specializationAr,
        if (specializationEn != null) 'specialization_en': specializationEn,
        'work_latitude': workLatitude,
        'work_longitude': workLongitude,
        'work_address': workAddress,
        'governorate_id': governorateId,
        'is_mobile': isMobile,
      },
      mapper: (json) =>
          ProfessionalProfile.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `GET /professional/profile` — fetch the current user's professional profile.
  Future<Result<ProfessionalProfile>> getProfile() {
    return get<ProfessionalProfile>(
      ApiEndpoints.professionals.myProfile,
      mapper: (json) =>
          ProfessionalProfile.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `PUT /professional/profile` — update professional profile fields.
  Future<Result<ProfessionalProfile>> updateProfile({
    int? categoryId,
    int? subcategoryId,
    String? customCategory,
    String? bioAr,
    String? bioEn,
    int? experienceYears,
    String? specializationAr,
    String? specializationEn,
    double? workLatitude,
    double? workLongitude,
    String? workAddress,
    int? governorateId,
    bool? isMobile,
  }) {
    return put<ProfessionalProfile>(
      ApiEndpoints.professionals.myProfile,
      data: {
        if (categoryId != null) 'category_id': categoryId,
        if (subcategoryId != null) 'subcategory_id': subcategoryId,
        if (customCategory != null) 'custom_category': customCategory,
        if (bioAr != null) 'bio_ar': bioAr,
        if (bioEn != null) 'bio_en': bioEn,
        if (experienceYears != null) 'experience_years': experienceYears,
        if (specializationAr != null) 'specialization_ar': specializationAr,
        if (specializationEn != null) 'specialization_en': specializationEn,
        if (workLatitude != null) 'work_latitude': workLatitude,
        if (workLongitude != null) 'work_longitude': workLongitude,
        if (workAddress != null) 'work_address': workAddress,
        if (governorateId != null) 'governorate_id': governorateId,
        if (isMobile != null) 'is_mobile': isMobile,
      },
      mapper: (json) =>
          ProfessionalProfile.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `PUT /professional/availability` — toggle available/unavailable.
  Future<Result<bool>> updateAvailability({required bool isAvailable}) {
    return put<bool>(
      ApiEndpoints.professionals.availability,
      data: {'is_available': isAvailable},
      mapper: (json) {
        if (json is Map<String, dynamic>) {
          return json['is_available'] as bool? ?? isAvailable;
        }
        return isAvailable;
      },
    );
  }

  /// `POST /professional/gallery` — upload a gallery image (multipart).
  Future<Result<GalleryImage>> uploadGalleryImage({
    required String filePath,
    String? caption,
    int sortOrder = 0,
  }) {
    return upload<GalleryImage>(
      ApiEndpoints.professionals.gallery,
      files: {'image': filePath},
      fields: {
        if (caption != null) 'caption': caption,
        'sort_order': sortOrder,
      },
      mapper: (json) =>
          GalleryImage.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `DELETE /professional/gallery/{id}` — remove a gallery image.
  Future<Result<void>> deleteGalleryImage(int imageId) {
    return delete<void>(
      ApiEndpoints.professionals.galleryItem(imageId.toString()),
      mapper: (_) {},
    );
  }
}

final professionalProfileRepositoryProvider =
    Provider<ProfessionalProfileRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ProfessionalProfileRepository(dio);
});
