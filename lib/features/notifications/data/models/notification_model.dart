class NotificationModel {
  final String id;
  final String type;
  final String shortType;
  final Map<String, dynamic> data;
  final DateTime? readAt;
  final bool isRead;
  final DateTime? createdAt;
  final String? humanReadableTime;

  const NotificationModel({
    required this.id,
    required this.type,
    required this.shortType,
    required this.data,
    this.readAt,
    required this.isRead,
    this.createdAt,
    this.humanReadableTime,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String,
      type: json['type'] as String? ?? '',
      shortType: json['short_type'] as String? ?? '',
      data: json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : const {},
      readAt: json['read_at'] != null
          ? DateTime.tryParse(json['read_at'] as String)
          : null,
      isRead: json['is_read'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      humanReadableTime: json['human_readable_time'] as String?,
    );
  }

  NotificationModel copyWith({bool? isRead, DateTime? readAt}) {
    return NotificationModel(
      id: id,
      type: type,
      shortType: shortType,
      data: data,
      readAt: readAt ?? this.readAt,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
      humanReadableTime: humanReadableTime,
    );
  }
}
