import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/websocket/realtime_provider.dart';
import '../../blocks/data/block_repository.dart';
import '../data/chat_repository.dart';
import '../data/models/conversation_model.dart';
import '../data/models/message_model.dart';

class ConversationListState {
  final List<ConversationModel> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final bool isLoadingMore;

  const ConversationListState({
    this.items = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
    this.isLoadingMore = false,
  });

  bool get hasNextPage => currentPage < lastPage;

  int get totalUnread =>
      items.fold<int>(0, (acc, c) => acc + c.unreadCount);

  ConversationListState copyWith({
    List<ConversationModel>? items,
    int? currentPage,
    int? lastPage,
    int? total,
    bool? isLoadingMore,
  }) {
    return ConversationListState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

/// Async notifier that owns the conversation list. Subscribes to the
/// authenticated user's private channel so incoming messages bump the
/// matching conversation, raise unread counts, and re-sort the list
/// without an extra REST round-trip.
///
/// Intentionally **not** auto-disposed: the bottom-nav badge needs the
/// total unread count even when the chat tab isn't visible, so the
/// notifier stays mounted for the life of the session.
class ConversationListNotifier
    extends AsyncNotifier<ConversationListState> {
  /// Tracks per-conversation WS subscriptions so incoming `message.sent`
  /// events bump the badge / preview even when the room isn't open.
  /// Each entry's [StreamSubscription] is owned by this notifier — the
  /// open chat room subscribes through its own provider, so canceling
  /// here does not interfere with `messages_provider`.
  final Map<String, StreamSubscription<MessageModel>> _convoSubs = {};

  @override
  Future<ConversationListState> build() async {
    // `select` so token rotations / profile edits don't tear the
    // WebSocket channel down — only a real identity change does.
    final userId = ref.watch(
      authStateProvider.select((s) => s.currentUser?.id),
    );
    ref.read(realtimeSessionProvider);

    _disposeAllConvoSubs();
    ref.onDispose(_disposeAllConvoSubs);

    final initial = await _fetchPage(1);
    if (userId != null && userId.isNotEmpty) {
      _syncConvoSubs(initial.items);
    }
    return initial;
  }

  Future<ConversationListState> _fetchPage(int page) async {
    final repo = ref.read(chatRepositoryProvider);
    final result = await repo.listConversations(page: page);
    return result.when(
      success: (paged) => ConversationListState(
        items: paged.data,
        currentPage: paged.meta.currentPage,
        lastPage: paged.meta.lastPage,
        total: paged.meta.total,
      ),
      failure: (e) => throw e,
    );
  }

  /// Append the next page. No-ops if a load is already in flight or
  /// there are no more pages to fetch.
  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null) return;
    if (current.isLoadingMore || !current.hasNextPage) return;

    state = AsyncData(current.copyWith(isLoadingMore: true));
    try {
      final next = await _fetchPage(current.currentPage + 1);
      final merged = [...current.items, ...next.items];
      state = AsyncData(
        ConversationListState(
          items: merged,
          currentPage: next.currentPage,
          lastPage: next.lastPage,
          total: next.total,
          isLoadingMore: false,
        ),
      );
      _syncConvoSubs(merged);
    } catch (_) {
      state = AsyncData(current.copyWith(isLoadingMore: false));
    }
  }

  /// Force a refetch of page 1 via a clean rebuild. Goes through
  /// [build] so the WebSocket channel is reattached with a fresh
  /// auth-aware subscription. Returns a future that resolves when the
  /// rebuild settles, so pull-to-refresh indicators can await it.
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  /// Locally clear the unread badge for [uuid]. Called immediately after
  /// the messages screen marks the conversation as read, so the badge
  /// disappears without waiting for the next list refetch.
  void markConversationRead(String uuid) {
    final current = state.valueOrNull;
    if (current == null) return;
    final updated = current.items
        .map((c) => c.uuid == uuid ? c.copyWith(unreadCount: 0) : c)
        .toList();
    state = AsyncData(current.copyWith(items: updated));
  }

  /// Locally drop a conversation from the list — used by the swipe-to-
  /// delete affordance and after a successful soft delete REST call.
  Future<void> deleteConversation(String uuid) async {
    final current = state.valueOrNull;
    if (current == null) return;
    final repo = ref.read(chatRepositoryProvider);
    final result = await repo.deleteConversation(uuid);
    result.when(
      success: (_) {
        final updated =
            current.items.where((c) => c.uuid != uuid).toList(growable: false);
        state = AsyncData(
          current.copyWith(
            items: updated,
            total: (current.total - 1).clamp(0, 1 << 30),
          ),
        );
        _detachConvo(uuid);
      },
      failure: (_) {
        // Surface failure by leaving state untouched — the screen still
        // shows the conversation so the user can retry.
      },
    );
  }

  /// Block the other participant of [uuid]. On success flag the
  /// conversation locally as blocked (keeping its list position) — the
  /// screen renders a "Blocked" badge and the room replaces the input
  /// with a read-only banner. Returns `true` when the API call
  /// succeeded so the UI can decide whether to show a confirmation or
  /// error snackbar.
  Future<bool> blockConversationPeer(String uuid) async {
    final current = state.valueOrNull;
    if (current == null) return false;
    final conv = current.items.firstWhere(
      (c) => c.uuid == uuid,
      orElse: () => throw StateError('Conversation $uuid not found'),
    );
    final peerId = conv.otherParticipant.id;
    if (peerId <= 0) return false;
    final repo = ref.read(chatRepositoryProvider);
    final result = await repo.blockUser(peerId);
    return result.when(
      success: (_) {
        final updated = current.items
            .map(
              (c) => c.uuid == uuid
                  ? c.copyWith(isBlocked: true, blockedByMe: true)
                  : c,
            )
            .toList(growable: false);
        state = AsyncData(current.copyWith(items: updated));
        return true;
      },
      failure: (_) => false,
    );
  }

  /// Lift a previously applied block. Mirrors [blockConversationPeer]
  /// but hits the `DELETE /blocks/{userId}` endpoint so the peer can
  /// resume messaging the current user.
  Future<bool> unblockConversationPeer(String uuid) async {
    final current = state.valueOrNull;
    if (current == null) return false;
    final conv = current.items.firstWhere(
      (c) => c.uuid == uuid,
      orElse: () => throw StateError('Conversation $uuid not found'),
    );
    final peerId = conv.otherParticipant.id;
    if (peerId <= 0) return false;
    final repo = ref.read(blockRepositoryProvider);
    final result = await repo.unblockUser(peerId);
    return result.when(
      success: (_) {
        final updated = current.items
            .map(
              (c) => c.uuid == uuid
                  ? c.copyWith(
                      isBlocked: c.blockedByOther,
                      blockedByMe: false,
                    )
                  : c,
            )
            .toList(growable: false);
        state = AsyncData(current.copyWith(items: updated));
        return true;
      },
      failure: (_) => false,
    );
  }

  /// Insert (or merge) a freshly created conversation. Used by chat
  /// entry points outside the list screen — e.g. tapping "Message" on
  /// a professional profile creates a conversation server-side and
  /// hands the result here so the list shows it on next visit.
  void upsertConversation(ConversationModel conversation) {
    final current = state.valueOrNull;
    if (current == null) return;
    final existingIndex =
        current.items.indexWhere((c) => c.uuid == conversation.uuid);
    final List<ConversationModel> next;
    if (existingIndex >= 0) {
      next = [...current.items];
      next[existingIndex] = conversation;
    } else {
      next = [conversation, ...current.items];
    }
    state = AsyncData(current.copyWith(items: next));
    _syncConvoSubs(next);
  }

  /// Apply a message the current user just sent via REST. The server
  /// doesn't broadcast the message back to the sender's own socket, so
  /// without this the sender's conversation list would keep the stale
  /// `last_message` from the previous fetch.
  void applyOutgoingMessage(String conversationUuid, MessageModel message) {
    _bumpConversation(
      conversationUuid: conversationUuid,
      message: message,
      fromMe: true,
    );
  }

  // ─── WebSocket plumbing ─────────────────────────────────────────────

  /// Make the set of subscribed channels match [items]: subscribe to any
  /// new uuid, drop any subscription whose conversation is no longer in
  /// the list.
  void _syncConvoSubs(List<ConversationModel> items) {
    final desired = items.map((c) => c.uuid).toSet();
    for (final uuid in _convoSubs.keys.toList()) {
      if (!desired.contains(uuid)) _detachConvo(uuid);
    }
    for (final c in items) {
      if (_convoSubs.containsKey(c.uuid)) continue;
      _attachConvo(c.uuid);
    }
  }

  void _attachConvo(String uuid) {
    final realtime = ref.read(realtimeServiceProvider);
    final sub = realtime.subscribeToConversation(uuid).listen(
      (msg) {
        // Laravel's `ShouldBroadcast` fans out to every subscriber on the
        // channel, including the sender's own socket. The optimistic-send
        // path (`applyOutgoingMessage`) already updated the list for us,
        // so skip the echoed frame to avoid double-bumping unread.
        final meId = ref.read(authStateProvider).currentUser?.idAsInt;
        if (meId != null && msg.senderId == meId) return;
        _bumpConversation(
          conversationUuid: uuid,
          message: msg,
          fromMe: false,
        );
      },
      onError: (e, st) {
        debugPrint('[Chat list WS] stream error on $uuid: $e\n$st');
      },
    );
    _convoSubs[uuid] = sub;
  }

  void _detachConvo(String uuid) {
    final sub = _convoSubs.remove(uuid);
    sub?.cancel();
  }

  void _disposeAllConvoSubs() {
    for (final uuid in _convoSubs.keys.toList()) {
      _detachConvo(uuid);
    }
  }

  /// Update (or fall back to refetch) the list entry for [conversationUuid]
  /// with a newly-arrived or newly-sent message. Increments unread only
  /// for incoming messages; the room's own `markAsRead` call still zeroes
  /// it when the user has the conversation open.
  void _bumpConversation({
    required String conversationUuid,
    required MessageModel message,
    required bool fromMe,
  }) {
    final current = state.valueOrNull;
    if (current == null) return;

    final idx = current.items.indexWhere((c) => c.uuid == conversationUuid);
    if (idx < 0) {
      // Unknown conversation (e.g. a brand-new thread started from the
      // other side). Refetch so the list picks it up and we'll subscribe
      // to it on the next build.
      refresh();
      return;
    }

    final existing = current.items[idx];
    final updated = existing.copyWith(
      lastMessage: message,
      lastMessageAt: message.createdAt,
      unreadCount:
          fromMe ? existing.unreadCount : existing.unreadCount + 1,
    );

    final next = <ConversationModel>[
      updated,
      ...current.items.sublist(0, idx),
      ...current.items.sublist(idx + 1),
    ];
    state = AsyncData(current.copyWith(items: next));
  }
}

final conversationListProvider =
    AsyncNotifierProvider<ConversationListNotifier, ConversationListState>(
  ConversationListNotifier.new,
);

/// Sum of unread messages across every conversation. Wired into the
/// bottom-nav chat badge so the indicator updates the moment a new
/// message lands on the user's WebSocket channel.
final unreadConversationsCountProvider = Provider<int>((ref) {
  final state = ref.watch(conversationListProvider);
  return state.maybeWhen(
    data: (s) => s.totalUnread,
    orElse: () => 0,
  );
});
