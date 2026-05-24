import 'message_model.dart';

/// The "other side" of a conversation as returned in the
/// `other_participant` block of the conversations endpoints.
///
/// The API only exposes a slim view of the user here — call sites that
/// need the full profile must hit `/professionals/{id}` separately.
class ConversationParticipant {
  final int id;
  final String? uuid;
  final String fullName;
  final String? avatarUrl;
  final String? phone;
  final bool isOnline;
  final DateTime? lastSeenAt;

  const ConversationParticipant({
    required this.id,
    this.uuid,
    required this.fullName,
    this.avatarUrl,
    this.phone,
    this.isOnline = false,
    this.lastSeenAt,
  });

  factory ConversationParticipant.fromJson(Map<String, dynamic> json) {
    return ConversationParticipant(
      id: _asInt(json['id']) ?? 0,
      uuid: json['uuid'] as String?,
      fullName: (json['full_name'] as String?)?.trim().isNotEmpty == true
          ? json['full_name'] as String
          : (json['name'] as String? ?? ''),
      avatarUrl: json['avatar_url'] as String?,
      phone: json['phone'] as String?,
      isOnline: json['is_online'] as bool? ?? false,
      lastSeenAt: _asDate(json['last_seen_at']),
    );
  }
}

/// Mirror of an entry in `data.conversations[]` (list endpoint) and of
/// the bare `data` payload returned by `POST /conversations`.
///
/// The API uses two routing keys: an integer [id] (database PK) and a
/// string [uuid] (URL key). All chat REST endpoints take the [uuid].
class ConversationModel {
  final int id;
  final String uuid;
  final int? serviceRequestId;
  final String? serviceRequestUuid;
  final ConversationParticipant otherParticipant;
  final MessageModel? lastMessage;
  final int unreadCount;
  final DateTime? lastMessageAt;
  final DateTime createdAt;
  final bool isBlocked;
  final bool blockedByMe;
  final bool blockedByOther;

  const ConversationModel({
    required this.id,
    required this.uuid,
    this.serviceRequestId,
    this.serviceRequestUuid,
    required this.otherParticipant,
    this.lastMessage,
    this.unreadCount = 0,
    this.lastMessageAt,
    required this.createdAt,
    this.isBlocked = false,
    this.blockedByMe = false,
    this.blockedByOther = false,
  });

  bool get hasActiveOrder => serviceRequestId != null;

  ConversationModel copyWith({
    ConversationParticipant? otherParticipant,
    MessageModel? lastMessage,
    int? unreadCount,
    DateTime? lastMessageAt,
    bool clearLastMessage = false,
    bool? isBlocked,
    bool? blockedByMe,
    bool? blockedByOther,
  }) {
    return ConversationModel(
      id: id,
      uuid: uuid,
      serviceRequestId: serviceRequestId,
      serviceRequestUuid: serviceRequestUuid,
      otherParticipant: otherParticipant ?? this.otherParticipant,
      lastMessage:
          clearLastMessage ? null : (lastMessage ?? this.lastMessage),
      unreadCount: unreadCount ?? this.unreadCount,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      createdAt: createdAt,
      isBlocked: isBlocked ?? this.isBlocked,
      blockedByMe: blockedByMe ?? this.blockedByMe,
      blockedByOther: blockedByOther ?? this.blockedByOther,
    );
  }

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    final participantJson = json['other_participant'];
    final srBlock = json['service_request'];
    final nestedSrUuid = srBlock is Map<String, dynamic>
        ? srBlock['uuid'] as String?
        : null;
    final blockedByMe = json['blocked_by_me'] as bool? ?? false;
    final blockedByOther = json['blocked_by_other'] as bool? ?? false;
    final isBlocked =
        (json['is_blocked'] as bool?) ?? (blockedByMe || blockedByOther);
    return ConversationModel(
      id: _asInt(json['id']) ?? 0,
      uuid: json['uuid'] as String? ?? '',
      serviceRequestId: _asInt(json['service_request_id']) ??
          (srBlock is Map<String, dynamic> ? _asInt(srBlock['id']) : null),
      serviceRequestUuid:
          (json['service_request_uuid'] as String?) ?? nestedSrUuid,
      otherParticipant: participantJson is Map<String, dynamic>
          ? ConversationParticipant.fromJson(participantJson)
          : const ConversationParticipant(id: 0, fullName: ''),
      lastMessage: json['last_message'] is Map<String, dynamic>
          ? MessageModel.fromJson(json['last_message'] as Map<String, dynamic>)
          : null,
      unreadCount: _asInt(json['unread_count']) ?? 0,
      lastMessageAt: _asDate(json['last_message_at']),
      createdAt: _asDate(json['created_at']) ?? DateTime.now(),
      isBlocked: isBlocked,
      blockedByMe: blockedByMe,
      blockedByOther: blockedByOther,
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
