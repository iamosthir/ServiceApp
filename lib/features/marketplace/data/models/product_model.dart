import '../../../../core/config/api_config.dart';
import '../../../home/data/models/category_model.dart';
import 'product_image_model.dart';
import 'store_model.dart';

/// `approval_status` enum on a product. Mirrors [StoreApprovalStatus]
/// since the backend uses the same vocabulary, but kept separate so we
/// can extend product-specific states later without touching stores.
enum ProductApprovalStatus {
  pending,
  approved,
  rejected;

  static ProductApprovalStatus fromApi(String? raw) {
    switch (raw) {
      case 'approved':
        return ProductApprovalStatus.approved;
      case 'rejected':
        return ProductApprovalStatus.rejected;
      case 'pending':
      default:
        return ProductApprovalStatus.pending;
    }
  }
}

/// Mirrors the ProductResource payload from the Hirfli API.
///
/// The `category` and nested `store` fields come back inflated on the
/// detail endpoint and most list endpoints — both are optional here so
/// the same model can hold a stripped-down list payload too.
class ProductModel {
  final int id;
  final int storeId;
  final String nameAr;
  final String nameEn;
  final String slug;
  final String? descriptionAr;
  final String? descriptionEn;
  final double? price;
  final CategoryModel? category;
  final ProductApprovalStatus approvalStatus;
  final bool isActive;
  final int viewCount;
  final String? rawPrimaryImageUrl;
  final List<ProductImageModel> images;
  final StoreModel? store;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ProductModel({
    required this.id,
    required this.storeId,
    required this.nameAr,
    required this.nameEn,
    required this.slug,
    this.descriptionAr,
    this.descriptionEn,
    this.price,
    this.category,
    required this.approvalStatus,
    required this.isActive,
    this.viewCount = 0,
    this.rawPrimaryImageUrl,
    this.images = const [],
    this.store,
    this.createdAt,
    this.updatedAt,
  });

  String name(String languageCode) =>
      languageCode == 'ar' ? nameAr : nameEn;

  String? description(String languageCode) =>
      languageCode == 'ar' ? descriptionAr : descriptionEn;

  String get primaryImageUrl => ApiConfig.imageUrl(rawPrimaryImageUrl);

  bool get isPendingApproval =>
      approvalStatus == ProductApprovalStatus.pending;

  /// Image URLs in display order — primary first when flagged, then the
  /// rest in `sort_order`. Falls back to the standalone primary URL if
  /// the array is empty.
  List<String> get galleryUrls {
    if (images.isEmpty) {
      final primary = primaryImageUrl;
      return primary.isEmpty ? const [] : [primary];
    }
    final sorted = [...images]..sort((a, b) {
        if (a.isPrimary != b.isPrimary) return a.isPrimary ? -1 : 1;
        return a.sortOrder.compareTo(b.sortOrder);
      });
    return sorted.map((i) => i.url).where((u) => u.isNotEmpty).toList();
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final imagesRaw = json['images'];
    final images = <ProductImageModel>[];
    if (imagesRaw is List) {
      for (final item in imagesRaw) {
        if (item is Map<String, dynamic>) {
          images.add(ProductImageModel.fromJson(item));
        }
      }
    }

    return ProductModel(
      id: _asInt(json['id']) ?? 0,
      storeId: _asInt(json['store_id']) ?? 0,
      nameAr: json['name_ar'] as String? ?? '',
      nameEn: json['name_en'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      descriptionAr: json['description_ar'] as String?,
      descriptionEn: json['description_en'] as String?,
      price: _asDouble(json['price']),
      category: json['category'] is Map<String, dynamic>
          ? CategoryModel.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      approvalStatus:
          ProductApprovalStatus.fromApi(json['approval_status'] as String?),
      isActive: json['is_active'] as bool? ?? false,
      viewCount: _asInt(json['view_count']) ?? 0,
      rawPrimaryImageUrl: json['primary_image_url'] as String?,
      images: images,
      store: json['store'] is Map<String, dynamic>
          ? StoreModel.fromJson(json['store'] as Map<String, dynamic>)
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
