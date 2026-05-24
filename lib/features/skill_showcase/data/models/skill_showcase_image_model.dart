import '../../../../core/config/api_config.dart';

/// One entry of the `images` array on a skill showcase detail response.
/// The API returns a relative `/storage/...` path in `image_path`.
class SkillShowcaseImageModel {
  final int id;
  final String? rawUrl;
  final int sortOrder;

  const SkillShowcaseImageModel({
    required this.id,
    this.rawUrl,
    this.sortOrder = 0,
  });

  String get url => ApiConfig.imageUrl(rawUrl);

  factory SkillShowcaseImageModel.fromJson(Map<String, dynamic> json) {
    return SkillShowcaseImageModel(
      id: _asInt(json['id']) ?? 0,
      rawUrl: json['image_path'] as String? ?? json['url'] as String?,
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
