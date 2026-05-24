class TicketReplyModel {
  final int id;
  final String body;
  final String? attachment;
  final bool isAdmin;
  final DateTime? createdAt;

  const TicketReplyModel({
    required this.id,
    required this.body,
    this.attachment,
    this.isAdmin = false,
    this.createdAt,
  });

  factory TicketReplyModel.fromJson(Map<String, dynamic> json) {
    return TicketReplyModel(
      id: json['id'] as int,
      body: json['body'] as String? ?? '',
      attachment: json['attachment'] as String?,
      isAdmin: json['is_admin'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }
}
