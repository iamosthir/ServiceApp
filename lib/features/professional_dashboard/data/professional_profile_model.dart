/// Model matching the `GET /professional/profile` and
/// `POST /professional/register` response shape from the Hirfli API.
class ProfessionalProfile {
  final int id;
  final ProfessionalUser? user;
  final ProfessionalCategory? category;
  final ProfessionalCategory? subcategory;
  final String? customCategory;
  final String? bioAr;
  final String? bioEn;
  final int? experienceYears;
  final String? specializationAr;
  final String? specializationEn;
  final WorkLocation? workLocation;
  final bool isAvailable;
  final bool isMobile;
  final double avgRating;
  final int totalRatings;
  final int completedOrders;
  final String approvalStatus;
  final List<GalleryImage> gallery;
  final double commissionRate;
  final DateTime? createdAt;

  const ProfessionalProfile({
    required this.id,
    this.user,
    this.category,
    this.subcategory,
    this.customCategory,
    this.bioAr,
    this.bioEn,
    this.experienceYears,
    this.specializationAr,
    this.specializationEn,
    this.workLocation,
    this.isAvailable = true,
    this.isMobile = true,
    this.avgRating = 0,
    this.totalRatings = 0,
    this.completedOrders = 0,
    this.approvalStatus = 'pending',
    this.gallery = const [],
    this.commissionRate = 0,
    this.createdAt,
  });

  factory ProfessionalProfile.fromJson(Map<String, dynamic> json) {
    return ProfessionalProfile(
      id: json['id'] as int,
      user: json['user'] is Map<String, dynamic>
          ? ProfessionalUser.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      category: json['category'] is Map<String, dynamic>
          ? ProfessionalCategory.fromJson(
              json['category'] as Map<String, dynamic>)
          : null,
      subcategory: json['subcategory'] is Map<String, dynamic>
          ? ProfessionalCategory.fromJson(
              json['subcategory'] as Map<String, dynamic>)
          : null,
      customCategory: json['custom_category'] as String?,
      bioAr: json['bio_ar'] as String?,
      bioEn: json['bio_en'] as String?,
      experienceYears: json['experience_years'] as int?,
      specializationAr: json['specialization_ar'] as String?,
      specializationEn: json['specialization_en'] as String?,
      workLocation: json['work_location'] is Map<String, dynamic>
          ? WorkLocation.fromJson(
              json['work_location'] as Map<String, dynamic>)
          : null,
      isAvailable: json['is_available'] as bool? ?? true,
      isMobile: json['is_mobile'] as bool? ?? true,
      avgRating: (json['avg_rating'] as num?)?.toDouble() ?? 0,
      totalRatings: json['total_ratings'] as int? ?? 0,
      completedOrders: json['completed_orders'] as int? ?? 0,
      approvalStatus: json['approval_status'] as String? ?? 'pending',
      gallery: (json['gallery'] as List<dynamic>?)
              ?.map(
                  (e) => GalleryImage.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      commissionRate: (json['commission_rate'] as num?)?.toDouble() ?? 0,
      createdAt: json['created_at'] is String
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  /// Returns the localized bio based on language code.
  String? bio(String langCode) => langCode == 'ar' ? bioAr : bioEn;

  /// Returns the localized specialization based on language code.
  String? specialization(String langCode) =>
      langCode == 'ar' ? specializationAr : specializationEn;
}

class ProfessionalUser {
  final int id;
  final String? uuid;
  final String? fullName;
  final String? avatarUrl;
  final bool isOnline;

  const ProfessionalUser({
    required this.id,
    this.uuid,
    this.fullName,
    this.avatarUrl,
    this.isOnline = false,
  });

  factory ProfessionalUser.fromJson(Map<String, dynamic> json) {
    return ProfessionalUser(
      id: json['id'] as int,
      uuid: json['uuid'] as String?,
      fullName: json['full_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      isOnline: json['is_online'] as bool? ?? false,
    );
  }
}

class ProfessionalCategory {
  final int id;
  final String? nameAr;
  final String? nameEn;
  final String? slug;
  final String? icon;
  final String? image;
  final int? parentId;
  final bool isActive;

  const ProfessionalCategory({
    required this.id,
    this.nameAr,
    this.nameEn,
    this.slug,
    this.icon,
    this.image,
    this.parentId,
    this.isActive = true,
  });

  factory ProfessionalCategory.fromJson(Map<String, dynamic> json) {
    return ProfessionalCategory(
      id: json['id'] as int,
      nameAr: json['name_ar'] as String?,
      nameEn: json['name_en'] as String?,
      slug: json['slug'] as String?,
      icon: json['icon'] as String?,
      image: json['image'] as String?,
      parentId: json['parent_id'] as int?,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  String? name(String langCode) => langCode == 'ar' ? nameAr : nameEn;
}

class WorkLocation {
  final double? latitude;
  final double? longitude;
  final String? address;
  final Governorate? governorate;

  const WorkLocation({
    this.latitude,
    this.longitude,
    this.address,
    this.governorate,
  });

  factory WorkLocation.fromJson(Map<String, dynamic> json) {
    return WorkLocation(
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      address: json['address'] as String?,
      governorate: json['governorate'] is Map<String, dynamic>
          ? Governorate.fromJson(json['governorate'] as Map<String, dynamic>)
          : null,
    );
  }
}

class Governorate {
  final int id;
  final String? nameAr;
  final String? nameEn;

  const Governorate({required this.id, this.nameAr, this.nameEn});

  factory Governorate.fromJson(Map<String, dynamic> json) {
    return Governorate(
      id: json['id'] as int,
      nameAr: json['name_ar'] as String?,
      nameEn: json['name_en'] as String?,
    );
  }

  String? name(String langCode) => langCode == 'ar' ? nameAr : nameEn;
}

class GalleryImage {
  final int id;
  final String? imageUrl;
  final String? caption;
  final int sortOrder;

  const GalleryImage({
    required this.id,
    this.imageUrl,
    this.caption,
    this.sortOrder = 0,
  });

  factory GalleryImage.fromJson(Map<String, dynamic> json) {
    return GalleryImage(
      id: json['id'] as int,
      imageUrl: json['image_url'] as String?,
      caption: json['caption'] as String?,
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }
}
