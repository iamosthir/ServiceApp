import '../../../../core/config/api_config.dart';
import '../../../home/data/models/governorate_model.dart';

/// `store_type` enum from the API. Used everywhere in the marketplace
/// feature to drive filter chips and badge colors.
enum StoreType {
  handmade,
  nonHandmade,
  mixed;

  /// Wire string the backend expects in `store_type` query/body params.
  String get apiValue {
    switch (this) {
      case StoreType.handmade:
        return 'handmade';
      case StoreType.nonHandmade:
        return 'non_handmade';
      case StoreType.mixed:
        return 'mixed';
    }
  }

  static StoreType fromApi(String? raw) {
    switch (raw) {
      case 'handmade':
        return StoreType.handmade;
      case 'non_handmade':
        return StoreType.nonHandmade;
      case 'mixed':
        return StoreType.mixed;
      default:
        return StoreType.handmade;
    }
  }
}

/// `approval_status` enum — controls whether the pending badge appears.
enum StoreApprovalStatus {
  pending,
  approved,
  rejected;

  static StoreApprovalStatus fromApi(String? raw) {
    switch (raw) {
      case 'approved':
        return StoreApprovalStatus.approved;
      case 'rejected':
        return StoreApprovalStatus.rejected;
      case 'pending':
      default:
        return StoreApprovalStatus.pending;
    }
  }
}

/// Lightweight owner block returned inline on each store payload.
class StoreOwner {
  final int id;
  final String? uuid;
  final String? fullName;
  final String? rawAvatarUrl;

  const StoreOwner({
    required this.id,
    this.uuid,
    this.fullName,
    this.rawAvatarUrl,
  });

  String get avatarUrl => ApiConfig.imageUrl(rawAvatarUrl);

  factory StoreOwner.fromJson(Map<String, dynamic> json) {
    return StoreOwner(
      id: _asInt(json['id']) ?? 0,
      uuid: json['uuid'] as String?,
      fullName: json['full_name'] as String?,
      rawAvatarUrl: json['avatar_url'] as String?,
    );
  }
}

/// Mirrors the StoreResource payload from the Hirfli API. Used for the
/// list endpoint (no products / no governorate sometimes), the detail
/// endpoint (products inlined), and the nested store on a product.
class StoreModel {
  final int id;
  final int userId;
  final String nameAr;
  final String nameEn;
  final String slug;
  final String? descriptionAr;
  final String? descriptionEn;
  final String? rawCoverImageUrl;
  final String? rawLogoUrl;
  final StoreType storeType;
  final StoreApprovalStatus approvalStatus;
  final bool isActive;
  final GovernorateModel? governorate;
  final String? phone;
  final String? whatsapp;
  final double avgRating;
  final int totalProducts;
  final int totalSales;
  final String? rejectionReason;
  final StoreOwner? owner;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const StoreModel({
    required this.id,
    required this.userId,
    required this.nameAr,
    required this.nameEn,
    required this.slug,
    this.descriptionAr,
    this.descriptionEn,
    this.rawCoverImageUrl,
    this.rawLogoUrl,
    required this.storeType,
    required this.approvalStatus,
    required this.isActive,
    this.governorate,
    this.phone,
    this.whatsapp,
    this.avgRating = 0,
    this.totalProducts = 0,
    this.totalSales = 0,
    this.rejectionReason,
    this.owner,
    this.createdAt,
    this.updatedAt,
  });

  String name(String languageCode) =>
      languageCode == 'ar' ? nameAr : nameEn;

  String? description(String languageCode) =>
      languageCode == 'ar' ? descriptionAr : descriptionEn;

  String get coverImageUrl => ApiConfig.imageUrl(rawCoverImageUrl);
  String get logoUrl => ApiConfig.imageUrl(rawLogoUrl);

  bool get isPendingApproval => approvalStatus == StoreApprovalStatus.pending;

  /// Two-letter initials for the placeholder avatar when no logo is set.
  /// Falls back to "?" if both names are empty.
  String get initials {
    final source = (nameEn.isNotEmpty ? nameEn : nameAr).trim();
    if (source.isEmpty) return '?';
    final parts = source.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.length >= 2
          ? parts.first.substring(0, 2).toUpperCase()
          : parts.first.toUpperCase();
    }
    return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }

  factory StoreModel.fromJson(Map<String, dynamic> json) {
    return StoreModel(
      id: _asInt(json['id']) ?? 0,
      userId: _asInt(json['user_id']) ?? 0,
      nameAr: json['name_ar'] as String? ?? '',
      nameEn: json['name_en'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      descriptionAr: json['description_ar'] as String?,
      descriptionEn: json['description_en'] as String?,
      rawCoverImageUrl: json['cover_image_url'] as String?,
      rawLogoUrl: json['logo_url'] as String?,
      storeType: StoreType.fromApi(json['store_type'] as String?),
      approvalStatus:
          StoreApprovalStatus.fromApi(json['approval_status'] as String?),
      isActive: json['is_active'] as bool? ?? false,
      governorate: json['governorate'] is Map<String, dynamic>
          ? GovernorateModel.fromJson(
              json['governorate'] as Map<String, dynamic>)
          : null,
      phone: json['phone'] as String?,
      whatsapp: json['whatsapp'] as String?,
      avgRating: _asDouble(json['avg_rating']) ?? 0,
      totalProducts: _asInt(json['total_products']) ?? 0,
      totalSales: _asInt(json['total_sales']) ?? 0,
      rejectionReason: json['rejection_reason'] as String?,
      owner: json['owner'] is Map<String, dynamic>
          ? StoreOwner.fromJson(json['owner'] as Map<String, dynamic>)
          : null,
      createdAt: _asDate(json['created_at']),
      updatedAt: _asDate(json['updated_at']),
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

DateTime? _asDate(dynamic value) {
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  if (value is DateTime) return value;
  return null;
}
