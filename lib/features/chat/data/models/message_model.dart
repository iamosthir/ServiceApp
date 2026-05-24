import '../../../../core/config/api_config.dart';

enum MessageType { text, image, location, system }

MessageType _parseType(dynamic raw) {
  switch (raw) {
    case 'image':
      return MessageType.image;
    case 'location':
      return MessageType.location;
    case 'system':
      return MessageType.system;
    case 'text':
    default:
      return MessageType.text;
  }
}

/// Local-only delivery state used by the optimistic-UI pipeline. The
/// API has no equivalent — server messages are always [delivered].
enum MessageDeliveryStatus { sending, sent, delivered, read, failed }

/// Mirror of an entry in `data.messages[]` and of the `data` payload
/// returned by `POST /conversations/{uuid}/messages`.
///
/// Optimistic messages constructed client-side use [clientId] to
/// reconcile against the server response — when the REST call returns,
/// the in-flight entry is replaced with the real one by matching
/// [clientId]. WebSocket broadcasts are deduped by [id] instead.
class MessageModel {
  final int id;
  final String? uuid;
  final int conversationId;
  final int senderId;
  final String? body;
  final MessageType type;
  final String? imagePath;
  final double? latitude;
  final double? longitude;
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;

  /// Local-only. Non-null for in-flight optimistic messages.
  final String? clientId;
  final MessageDeliveryStatus deliveryStatus;

  const MessageModel({
    required this.id,
    this.uuid,
    required this.conversationId,
    required this.senderId,
    this.body,
    required this.type,
    this.imagePath,
    this.latitude,
    this.longitude,
    this.isRead = false,
    this.readAt,
    required this.createdAt,
    this.clientId,
    this.deliveryStatus = MessageDeliveryStatus.delivered,
  });

  /// Absolute URL for [imagePath]. Empty string when there's no image.
  String get imageUrl => ApiConfig.imageUrl(imagePath);

  /// Optimistic placeholders carry a [clientId]; reconciled server
  /// responses always clear it via `copyWith(clearClientId: true)`.
  bool get isOptimistic => clientId != null;

  MessageModel copyWith({
    int? id,
    String? uuid,
    bool? isRead,
    DateTime? readAt,
    MessageDeliveryStatus? deliveryStatus,
    String? clientId,
    bool clearClientId = false,
  }) {
    return MessageModel(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      conversationId: conversationId,
      senderId: senderId,
      body: body,
      type: type,
      imagePath: imagePath,
      latitude: latitude,
      longitude: longitude,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt,
      clientId: clearClientId ? null : (clientId ?? this.clientId),
      deliveryStatus: deliveryStatus ?? this.deliveryStatus,
    );
  }

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: _asInt(json['id']) ?? 0,
      uuid: json['uuid'] as String?,
      conversationId: _asInt(json['conversation_id']) ?? 0,
      senderId: _asInt(json['sender_id']) ?? 0,
      body: json['body'] as String?,
      type: _parseType(json['type']),
      imagePath: json['image_url'] as String? ?? json['image_path'] as String?,
      latitude: _asDouble(json['latitude']),
      longitude: _asDouble(json['longitude']),
      isRead: json['is_read'] as bool? ?? false,
      readAt: _asDate(json['read_at']),
      createdAt: _asDate(json['created_at']) ?? DateTime.now(),
    );
  }

  /// Reconstruct a message from the WebSocket `message.sent` payload.
  ///
  /// Laravel can broadcast either a flat payload (when the event exposes
  /// discrete scalar properties) or a wrapped one like `{"message": {...}}`
  /// (when the event has a public `$message` model). Accept both by
  /// unwrapping a `message` / `data` envelope if present.
  factory MessageModel.fromBroadcast(Map<String, dynamic> json) {
    final inner = (json['message'] is Map<String, dynamic>)
        ? json['message'] as Map<String, dynamic>
        : (json['data'] is Map<String, dynamic>)
            ? json['data'] as Map<String, dynamic>
            : json;
    return MessageModel(
      id: _asInt(inner['message_id']) ?? _asInt(inner['id']) ?? 0,
      uuid: inner['uuid'] as String?,
      conversationId: _asInt(inner['conversation_id']) ??
          _asInt(json['conversation_id']) ??
          0,
      senderId: _asInt(inner['sender_id']) ?? 0,
      body: inner['body'] as String?,
      type: _parseType(inner['type']),
      imagePath:
          inner['image_path'] as String? ?? inner['image_url'] as String?,
      latitude: _asDouble(inner['latitude']),
      longitude: _asDouble(inner['longitude']),
      createdAt: _asDate(inner['created_at']) ?? DateTime.now(),
    );
  }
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

DateTime? _asDate(dynamic value) {
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  if (value is DateTime) return value;
  return null;
}
