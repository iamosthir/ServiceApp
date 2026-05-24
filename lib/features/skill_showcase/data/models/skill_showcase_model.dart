import '../../../../core/config/api_config.dart';
import '../../../home/data/models/category_model.dart';
import 'skill_showcase_image_model.dart';

/// `approval_status` enum for a skill showcase.
enum ShowcaseApprovalStatus {
  pending,
  approved,
  rejected;

  static ShowcaseApprovalStatus fromApi(String? raw) {
    switch (raw) {
      case 'approved':
        return ShowcaseApprovalStatus.approved;
      case 'rejected':
        return ShowcaseApprovalStatus.rejected;
      case 'pending':
      default:
        return ShowcaseApprovalStatus.pending;
    }
  }
}

/// Lightweight owner block returned inline on each showcase payload.
class ShowcaseOwner {
  final int id;
  final String? uuid;
  final String? fullName;
  final String? rawAvatarUrl;

  const ShowcaseOwner({
    required this.id,
    this.uuid,
    this.fullName,
    this.rawAvatarUrl,
  });

  String get avatarUrl => ApiConfig.imageUrl(rawAvatarUrl);

  factory ShowcaseOwner.fromJson(Map<String, dynamic> json) {
    return ShowcaseOwner(
      id: _asInt(json['id']) ?? 0,
      uuid: json['uuid'] as String?,
      fullName: json['full_name'] as String?,
      rawAvatarUrl: json['avatar_url'] as String?,
    );
  }
}

/// Mirrors the SkillShowcaseResource payload from the Hirfli API.
///
/// The list endpoint returns a compact version (no `images`, no `updated_at`).
/// The detail endpoint returns the full version with `images[]` and
/// `updated_at`.
class SkillShowcaseModel {
  final int id;
  final ShowcaseOwner? user;
  final String titleAr;
  final String titleEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final String? technicalDetails;
  final CategoryModel? category;
  final ShowcaseApprovalStatus approvalStatus;
  final double avgRating;
  final int totalRatings;
  final int completedOrders;
  final String? rawCoverImageUrl;
  final List<SkillShowcaseImageModel> images;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const SkillShowcaseModel({
    required this.id,
    this.user,
    required this.titleAr,
    required this.titleEn,
    this.descriptionAr,
    this.descriptionEn,
    this.technicalDetails,
    this.category,
    required this.approvalStatus,
    this.avgRating = 0,
    this.totalRatings = 0,
    this.completedOrders = 0,
    this.rawCoverImageUrl,
    this.images = const [],
    this.createdAt,
    this.updatedAt,
  });

  String title(String languageCode) =>
      languageCode == 'ar' ? titleAr : (titleEn.isNotEmpty ? titleEn : titleAr);

  String? description(String languageCode) =>
      languageCode == 'ar' ? descriptionAr : descriptionEn;

  String get coverImageUrl => ApiConfig.imageUrl(rawCoverImageUrl);

  bool get isPendingApproval =>
      approvalStatus == ShowcaseApprovalStatus.pending;

  /// Owner display name — falls back to '?' if missing.
  String get ownerName => user?.fullName ?? '?';

  /// First character of the owner name for avatar placeholder.
  String get ownerInitial {
    final name = ownerName;
    return name.isNotEmpty ? name.substring(0, 1) : '?';
  }

  /// All image URLs in sort order. Falls back to [coverImageUrl] when
  /// the `images` array is empty.
  List<String> get galleryUrls {
    if (images.isEmpty) {
      final cover = coverImageUrl;
      return cover.isEmpty ? const [] : [cover];
    }
    final sorted = [...images]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return sorted.map((i) => i.url).where((u) => u.isNotEmpty).toList();
  }

  factory SkillShowcaseModel.fromJson(Map<String, dynamic> json) {
    final imagesRaw = json['images'];
    final images = <SkillShowcaseImageModel>[];
    if (imagesRaw is List) {
      for (final item in imagesRaw) {
        if (item is Map<String, dynamic>) {
          images.add(SkillShowcaseImageModel.fromJson(item));
        }
      }
    }

    return SkillShowcaseModel(
      id: _asInt(json['id']) ?? 0,
      user: json['user'] is Map<String, dynamic>
          ? ShowcaseOwner.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      titleAr: json['title_ar'] as String? ?? '',
      titleEn: json['title_en'] as String? ?? '',
      descriptionAr: json['description_ar'] as String?,
      descriptionEn: json['description_en'] as String?,
      technicalDetails: json['technical_details'] as String?,
      category: json['category'] is Map<String, dynamic>
          ? CategoryModel.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      approvalStatus:
          ShowcaseApprovalStatus.fromApi(json['approval_status'] as String?),
      avgRating: _asDouble(json['avg_rating']) ?? 0,
      totalRatings: _asInt(json['total_ratings']) ?? 0,
      completedOrders: _asInt(json['completed_orders']) ?? 0,
      rawCoverImageUrl: json['cover_image_url'] as String?,
      images: images,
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
