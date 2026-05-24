/// Mirrors one entry in `GET /governorates`.
class GovernorateModel {
  final int id;
  final String nameAr;
  final String nameEn;
  final double latitude;
  final double longitude;
  final int sortOrder;

  const GovernorateModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.latitude,
    required this.longitude,
    required this.sortOrder,
  });

  String name(String languageCode) =>
      languageCode == 'ar' ? nameAr : nameEn;

  factory GovernorateModel.fromJson(Map<String, dynamic> json) {
    return GovernorateModel(
      id: _asInt(json['id']) ?? 0,
      nameAr: json['name_ar'] as String? ?? '',
      nameEn: json['name_en'] as String? ?? '',
      latitude: _asDouble(json['latitude']) ?? 0,
      longitude: _asDouble(json['longitude']) ?? 0,
      sortOrder: _asInt(json['sort_order']) ?? 0,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GovernorateModel && other.id == id);

  @override
  int get hashCode => id.hashCode;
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
