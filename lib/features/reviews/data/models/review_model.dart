import '../../../../core/config/api_config.dart';

class ReviewerModel {
  final int id;
  final String? uuid;
  final String fullName;
  final String? rawAvatarUrl;

  const ReviewerModel({
    required this.id,
    this.uuid,
    required this.fullName,
    this.rawAvatarUrl,
  });

  String get avatarUrl => ApiConfig.imageUrl(rawAvatarUrl);

  factory ReviewerModel.fromJson(Map<String, dynamic> json) {
    return ReviewerModel(
      id: json['id'] as int,
      uuid: json['uuid'] as String?,
      fullName: json['full_name'] as String? ?? '',
      rawAvatarUrl: json['avatar_url'] as String?,
    );
  }
}

class ReviewModel {
  final int id;
  final int rating;
  final String? comment;
  final DateTime? createdAt;
  final ReviewerModel? reviewer;

  const ReviewModel({
    required this.id,
    required this.rating,
    this.comment,
    this.createdAt,
    this.reviewer,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] as int,
      rating: json['rating'] as int? ?? 0,
      comment: json['comment'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      reviewer: json['reviewer'] is Map<String, dynamic>
          ? ReviewerModel.fromJson(json['reviewer'] as Map<String, dynamic>)
          : null,
    );
  }
}
