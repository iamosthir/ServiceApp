import 'ticket_reply_model.dart';

class TicketModel {
  final int id;
  final String uuid;
  final String subject;
  final String description;
  final String priority;
  final String status;
  final int? serviceRequestId;
  final DateTime? resolvedAt;
  final int repliesCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<TicketReplyModel> replies;

  const TicketModel({
    required this.id,
    required this.uuid,
    required this.subject,
    required this.description,
    required this.priority,
    required this.status,
    this.serviceRequestId,
    this.resolvedAt,
    this.repliesCount = 0,
    this.createdAt,
    this.updatedAt,
    this.replies = const [],
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    final rawReplies = json['replies'] as List?;
    return TicketModel(
      id: json['id'] as int,
      uuid: json['uuid'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      description: json['description'] as String? ?? '',
      priority: json['priority'] as String? ?? 'medium',
      status: json['status'] as String? ?? 'open',
      serviceRequestId: json['service_request_id'] as int?,
      resolvedAt: json['resolved_at'] != null
          ? DateTime.tryParse(json['resolved_at'] as String)
          : null,
      repliesCount: json['replies_count'] as int? ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
      replies: rawReplies != null
          ? rawReplies
              .whereType<Map<String, dynamic>>()
              .map(TicketReplyModel.fromJson)
              .toList()
          : const [],
    );
  }

  TicketModel copyWith({
    List<TicketReplyModel>? replies,
    String? status,
  }) {
    return TicketModel(
      id: id,
      uuid: uuid,
      subject: subject,
      description: description,
      priority: priority,
      status: status ?? this.status,
      serviceRequestId: serviceRequestId,
      resolvedAt: resolvedAt,
      repliesCount: repliesCount,
      createdAt: createdAt,
      updatedAt: updatedAt,
      replies: replies ?? this.replies,
    );
  }
}
