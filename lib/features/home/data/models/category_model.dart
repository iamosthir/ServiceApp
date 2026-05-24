import '../../../../core/config/api_config.dart';

/// Mirrors one category object from `GET /home.featured_categories`
/// and `GET /categories`. The `icon` / `image` fields come back as
/// relative `/storage/...` paths — use [iconUrl] / [imageUrl].
class CategoryModel {
  final int id;
  final String nameAr;
  final String nameEn;
  final String slug;
  final String? iconPath;
  final String? imagePath;
  final String? descriptionAr;
  final String? descriptionEn;
  final int? parentId;
  final int sortOrder;
  final bool isActive;
  final int childrenCount;

  const CategoryModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.slug,
    this.iconPath,
    this.imagePath,
    this.descriptionAr,
    this.descriptionEn,
    this.parentId,
    required this.sortOrder,
    required this.isActive,
    this.childrenCount = 0,
  });

  String name(String languageCode) =>
      languageCode == 'ar' ? nameAr : nameEn;

  String? description(String languageCode) =>
      languageCode == 'ar' ? descriptionAr : descriptionEn;

  String get iconUrl => ApiConfig.imageUrl(iconPath);
  String get imageUrl => ApiConfig.imageUrl(imagePath);

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: _asInt(json['id']) ?? 0,
      nameAr: json['name_ar'] as String? ?? '',
      nameEn: json['name_en'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      iconPath: json['icon'] as String?,
      imagePath: json['image'] as String?,
      descriptionAr: json['description_ar'] as String?,
      descriptionEn: json['description_en'] as String?,
      parentId: _asInt(json['parent_id']),
      sortOrder: _asInt(json['sort_order']) ?? 0,
      isActive: json['is_active'] as bool? ?? true,
      childrenCount: _asInt(json['children_count']) ?? 0,
    );
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
