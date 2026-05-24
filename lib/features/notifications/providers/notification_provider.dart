import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/websocket/realtime_provider.dart';
import '../data/models/notification_model.dart';
import '../data/notification_repository.dart';

// ─── Notification List State ─────────────────────────────────────────

class NotificationListState {
  final List<NotificationModel> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final int unreadCount;
  final bool isLoadingMore;

  const NotificationListState({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.unreadCount,
    this.isLoadingMore = false,
  });

  bool get hasNextPage => currentPage < lastPage;

  NotificationListState copyWith({
    List<NotificationModel>? items,
    int? currentPage,
    int? lastPage,
    int? total,
    int? unreadCount,
    bool? isLoadingMore,
  }) {
    return NotificationListState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      unreadCount: unreadCount ?? this.unreadCount,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

// ─── Notification List Notifier ──────────────────────────────────────

class NotificationListNotifier
    extends AutoDisposeAsyncNotifier<NotificationListState> {
  @override
  Future<NotificationListState> build() => _fetchPage(page: 1);

  Future<NotificationListState> _fetchPage({required int page}) async {
    final repo = ref.read(notificationRepositoryProvider);
    final result = await repo.listNotifications(page: page);
    return result.when(
      success: (resp) => NotificationListState(
        items: resp.notifications,
        currentPage: resp.meta.currentPage,
        lastPage: resp.meta.lastPage,
        total: resp.meta.total,
        unreadCount: resp.unreadCount,
      ),
      failure: (error) => throw error,
    );
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || current.isLoadingMore || !current.hasNextPage) return;

    state = AsyncData(current.copyWith(isLoadingMore: true));

    final repo = ref.read(notificationRepositoryProvider);
    final result = await repo.listNotifications(
      page: current.currentPage + 1,
    );

    result.when(
      success: (resp) {
        state = AsyncData(current.copyWith(
          items: [...current.items, ...resp.notifications],
          currentPage: resp.meta.currentPage,
          lastPage: resp.meta.lastPage,
          total: resp.meta.total,
          unreadCount: resp.unreadCount,
          isLoadingMore: false,
        ));
      },
      failure: (_) {
        state = AsyncData(current.copyWith(isLoadingMore: false));
      },
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchPage(page: 1));
  }

  Future<void> markRead(String notificationId) async {
    final current = state.valueOrNull;
    if (current == null) return;

    // Optimistic UI
    final updatedItems = current.items.map((n) {
      if (n.id == notificationId) {
        return n.copyWith(isRead: true, readAt: DateTime.now());
      }
      return n;
    }).toList();
    final wasUnread =
        current.items.any((n) => n.id == notificationId && !n.isRead);
    state = AsyncData(current.copyWith(
      items: updatedItems,
      unreadCount: wasUnread
          ? (current.unreadCount - 1).clamp(0, current.total)
          : current.unreadCount,
    ));

    final repo = ref.read(notificationRepositoryProvider);
    await repo.markRead(notificationId);
  }

  Future<void> markAllRead() async {
    final current = state.valueOrNull;
    if (current == null) return;

    // Optimistic UI
    final updatedItems = current.items
        .map((n) => n.copyWith(isRead: true, readAt: DateTime.now()))
        .toList();
    state = AsyncData(current.copyWith(
      items: updatedItems,
      unreadCount: 0,
    ));

    final repo = ref.read(notificationRepositoryProvider);
    await repo.markAllRead();
  }

  /// Called when a new notification arrives via WebSocket.
  void onNewNotification(Map<String, dynamic> data) {
    final current = state.valueOrNull;
    if (current == null) return;

    final notification = NotificationModel.fromJson(data);
    state = AsyncData(current.copyWith(
      items: [notification, ...current.items],
      total: current.total + 1,
      unreadCount: current.unreadCount + 1,
    ));
  }
}

final notificationListProvider = AutoDisposeAsyncNotifierProvider<
    NotificationListNotifier, NotificationListState>(
  NotificationListNotifier.new,
);

// ─── Unread Count Provider ───────────────────────────────────────────

/// Exposes the unread notification count for use by the bell badge.
/// Falls back to 0 while loading or on error.
final unreadNotificationCountProvider = Provider<int>((ref) {
  final asyncState = ref.watch(notificationListProvider);
  return asyncState.valueOrNull?.unreadCount ?? 0;
});

// ─── WebSocket Listener ──────────────────────────────────────────────

/// Real-time notification listener — intentionally a no-op right now.
///
/// The backend `private-user.{id}` channel currently broadcasts only
/// service-request and professional events, not a generic `notification`.
/// Until that's added on the server, this provider stays as a placeholder
/// that `NotificationListNotifier.onNewNotification` can be hooked back
/// into in one line.
final notificationWsProvider = Provider<void>((ref) {
  // Keep the realtime session alive so other WS subscribers don't get
  // torn down if this provider is the only watcher in a given screen
  // tree.
  ref.watch(realtimeSessionProvider);
});
