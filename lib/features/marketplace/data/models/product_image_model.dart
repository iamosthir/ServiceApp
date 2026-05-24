import '../../../../core/config/api_config.dart';

/// One entry of the `images` array on a product. The API returns either
/// a relative `/storage/...` path or an absolute S3 URL, both flow
/// through [ApiConfig.imageUrl] so widgets can use [url] directly.
class ProductImageModel {
  final int id;
  final String? rawUrl;
  final bool isPrimary;
  final int sortOrder;

  const ProductImageModel({
    required this.id,
    this.rawUrl,
    this.isPrimary = false,
    this.sortOrder = 0,
  });

  String get url => ApiConfig.imageUrl(rawUrl);

  factory ProductImageModel.fromJson(Map<String, dynamic> json) {
    return ProductImageModel(
      id: _asInt(json['id']) ?? 0,
      rawUrl: json['url'] as String?,
      isPrimary: json['is_primary'] as bool? ?? false,
      sortOrder: _asInt(json['sort_order']) ?? 0,
    );
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
