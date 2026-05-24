import '../../../../core/config/api_config.dart';

/// Mirrors one entry in `GET /home.banners` and `GET /banners`.
/// The API returns paths like `/storage/banners/01...png` — use
/// [imageUrl] to resolve the absolute URL via [ApiConfig.imageUrl].
class BannerModel {
  final int id;
  final String titleAr;
  final String titleEn;
  final String? subtitleAr;
  final String? subtitleEn;
  final String? imagePath;
  final String type;
  final String actionType;
  final String? actionValue;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final int sortOrder;

  const BannerModel({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    this.subtitleAr,
    this.subtitleEn,
    this.imagePath,
    required this.type,
    required this.actionType,
    this.actionValue,
    this.startsAt,
    this.endsAt,
    required this.sortOrder,
  });

  String get imageUrl => ApiConfig.imageUrl(imagePath);

  String title(String languageCode) =>
      languageCode == 'ar' ? titleAr : titleEn;

  String? subtitle(String languageCode) =>
      languageCode == 'ar' ? subtitleAr : subtitleEn;

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: _asInt(json['id']) ?? 0,
      titleAr: json['title_ar'] as String? ?? '',
      titleEn: json['title_en'] as String? ?? '',
      subtitleAr: json['subtitle_ar'] as String?,
      subtitleEn: json['subtitle_en'] as String?,
      imagePath: json['image_url'] as String?,
      type: json['type'] as String? ?? 'offer',
      actionType: json['action_type'] as String? ?? 'none',
      actionValue: json['action_value'] as String?,
      startsAt: _asDate(json['starts_at']),
      endsAt: _asDate(json['ends_at']),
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

DateTime? _asDate(dynamic value) {
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  if (value is DateTime) return value;
  return null;
}
