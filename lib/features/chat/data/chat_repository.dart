import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/base_repository.dart';
import '../../../core/models/api_response.dart';
import '../../../core/models/paginated_response.dart';
import 'models/conversation_model.dart';
import 'models/message_model.dart';

/// Bundle returned by `GET /conversations/{uuid}`. Contains the
/// conversation header and a single page of messages — paginated under
/// the same envelope.
class ConversationDetail {
  final ConversationModel conversation;
  final PaginatedResponse<MessageModel> messages;

  const ConversationDetail({
    required this.conversation,
    required this.messages,
  });
}

/// Repository for the `Conversations & Messages` folder of the Hirfli API
/// collection. Every method returns a [Result] envelope so providers can
/// pattern-match on success/failure without touching Dio types.
class ChatRepository extends BaseRepository {
  ChatRepository(super.dio);

  /// `GET /conversations` — paginated list of the authenticated user's
  /// conversations, sorted by `last_message_at` descending on the
  /// backend.
  Future<Result<PaginatedResponse<ConversationModel>>> listConversations({
    int page = 1,
    int perPage = 20,
  }) {
    return get<PaginatedResponse<ConversationModel>>(
      ApiEndpoints.conversations.list,
      queryParameters: {
        'page': page,
        'per_page': perPage,
      },
      mapper: _conversationsPaginator,
    );
  }

  /// `POST /conversations` — start (or fetch the existing) conversation
  /// with a recipient. The backend returns the conversation directly
  /// under `data` (not nested), and reuses an existing row when one
  /// already exists with the same participants.
  Future<Result<ConversationModel>> createConversation({
    required int recipientId,
    int? serviceRequestId,
  }) {
    return post<ConversationModel>(
      ApiEndpoints.conversations.create,
      data: {
        'recipient_id': recipientId,
        'service_request_id': ?serviceRequestId,
      },
      mapper: (json) =>
          ConversationModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `GET /conversations/{uuid}` — conversation header plus one page of
  /// messages. The backend nests the conversation under
  /// `data.conversation` and the messages under `data.messages`, both
  /// alongside a `data.meta` paginator block.
  Future<Result<ConversationDetail>> getConversation(
    String uuid, {
    int page = 1,
    int perPage = 30,
  }) {
    return get<ConversationDetail>(
      ApiEndpoints.conversations.detail(uuid),
      queryParameters: {
        'page': page,
        'per_page': perPage,
      },
      mapper: (json) {
        if (json is! Map<String, dynamic>) {
          throw const FormatException('Malformed conversation detail payload');
        }
        final convJson = json['conversation'];
        final msgList = json['messages'];
        final meta = json['meta'];

        return ConversationDetail(
          conversation: convJson is Map<String, dynamic>
              ? ConversationModel.fromJson(convJson)
              : throw const FormatException('Missing conversation block'),
          messages: PaginatedResponse<MessageModel>.fromJson(
            <String, dynamic>{
              'data': msgList ?? const <dynamic>[],
              'meta': meta ?? const <String, dynamic>{},
            },
            MessageModel.fromJson,
          ),
        );
      },
    );
  }

  /// `POST /conversations/{uuid}/messages` (text variant) — JSON body.
  Future<Result<MessageModel>> sendTextMessage({
    required String conversationUuid,
    required String body,
  }) {
    return post<MessageModel>(
      ApiEndpoints.messages.send(conversationUuid),
      data: {
        'type': 'text',
        'body': body,
      },
      mapper: (json) => MessageModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `POST /conversations/{uuid}/messages` (image variant) — multipart
  /// form-data with an `image` file part. Forwards [onSendProgress] so
  /// the UI can render an upload progress indicator.
  Future<Result<MessageModel>> sendImageMessage({
    required String conversationUuid,
    required String imagePath,
    void Function(int sent, int total)? onSendProgress,
  }) {
    return upload<MessageModel>(
      ApiEndpoints.messages.send(conversationUuid),
      files: {'image': imagePath},
      fields: const {'type': 'image'},
      onSendProgress: onSendProgress,
      mapper: (json) => MessageModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `POST /conversations/{uuid}/messages` (location variant) — JSON
  /// body with lat/lng pair.
  Future<Result<MessageModel>> sendLocationMessage({
    required String conversationUuid,
    required double latitude,
    required double longitude,
  }) {
    return post<MessageModel>(
      ApiEndpoints.messages.send(conversationUuid),
      data: {
        'type': 'location',
        'latitude': latitude,
        'longitude': longitude,
      },
      mapper: (json) => MessageModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `PUT /conversations/{uuid}/read` — mark every message in the
  /// conversation as read for the current user.
  Future<Result<void>> markAsRead(String conversationUuid) {
    return put<void>(
      ApiEndpoints.conversations.markRead(conversationUuid),
      mapper: (_) {},
    );
  }

  /// `DELETE /conversations/{uuid}` — soft delete. The backend hides the
  /// conversation from the current user's list but leaves the row in
  /// place for the other participant.
  Future<Result<void>> deleteConversation(String conversationUuid) {
    return delete<void>(
      ApiEndpoints.conversations.delete(conversationUuid),
      mapper: (_) {},
    );
  }

  /// `POST /blocks` — block a user. The backend enforces the block on
  /// both directions (new conversations and incoming messages).
  Future<Result<void>> blockUser(int userId) {
    return post<void>(
      ApiEndpoints.blocks.create,
      data: {'user_id': userId},
      mapper: (_) {},
    );
  }
}

/// Custom paginator unwrap for the conversations list. The backend nests
/// the array under `conversations` instead of the standard `data` key,
/// so we re-wrap before delegating to [PaginatedResponse.fromJson].
PaginatedResponse<ConversationModel> _conversationsPaginator(dynamic json) {
  if (json is Map<String, dynamic>) {
    final wrapped = <String, dynamic>{
      'data': json['conversations'] ?? const <dynamic>[],
      'meta': json['meta'] ?? const <String, dynamic>{},
    };
    return PaginatedResponse<ConversationModel>.fromJson(
      wrapped,
      ConversationModel.fromJson,
    );
  }
  return const PaginatedResponse<ConversationModel>(
    data: <ConversationModel>[],
    meta: PaginationMeta(
      currentPage: 1,
      lastPage: 1,
      perPage: 0,
      total: 0,
      from: 0,
      to: 0,
    ),
  );
}

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(ref.watch(dioProvider));
});
