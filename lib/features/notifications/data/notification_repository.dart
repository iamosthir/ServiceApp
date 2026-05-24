import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/base_repository.dart';
import '../../../core/models/api_response.dart';
import '../../../core/models/paginated_response.dart';
import 'models/notification_model.dart';

/// Custom response for notifications since the API wraps data in
/// `{ notifications: [...], meta: { ..., unread_count } }` instead
/// of the standard `{ data: [...], meta: {...} }`.
class NotificationsResponse {
  final List<NotificationModel> notifications;
  final PaginationMeta meta;
  final int unreadCount;

  const NotificationsResponse({
    required this.notifications,
    required this.meta,
    required this.unreadCount,
  });
}

class NotificationRepository extends BaseRepository {
  NotificationRepository(super.dio);

  /// `GET /notifications` — paginated notifications list.
  /// The API wraps data as `{ notifications: [...], meta: {..., unread_count} }`.
  Future<Result<NotificationsResponse>> listNotifications({
    int page = 1,
    int perPage = 20,
  }) {
    return get<NotificationsResponse>(
      ApiEndpoints.notifications.list,
      queryParameters: {
        'page': page,
        'per_page': perPage,
      },
      mapper: (json) {
        final map = json as Map<String, dynamic>;
        final rawList = map['notifications'] as List? ?? [];
        final items = rawList
            .whereType<Map<String, dynamic>>()
            .map(NotificationModel.fromJson)
            .toList();

        final metaJson = map['meta'] is Map<String, dynamic>
            ? map['meta'] as Map<String, dynamic>
            : map;
        final meta = PaginationMeta.fromJson(metaJson);
        final unreadCount = _asInt(metaJson['unread_count']) ?? 0;

        return NotificationsResponse(
          notifications: items,
          meta: meta,
          unreadCount: unreadCount,
        );
      },
    );
  }

  /// `PUT /notifications/{id}/read` — mark one notification as read.
  Future<Result<void>> markRead(String id) {
    return put<void>(
      ApiEndpoints.notifications.read(id),
      mapper: (_) {},
    );
  }

  /// `PUT /notifications/read-all` — mark all notifications as read.
  Future<Result<void>> markAllRead() {
    return put<void>(
      ApiEndpoints.notifications.readAll,
      mapper: (_) {},
    );
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(ref.watch(dioProvider));
});
