import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/models/api_response.dart';
import '../../../core/websocket/realtime_provider.dart';
import '../data/chat_repository.dart';
import '../data/models/conversation_model.dart';
import '../data/models/message_model.dart';
import 'chat_provider.dart';

class MessagesState {
  /// Conversation header (peer profile, active order link, etc.).
  final ConversationModel? conversation;

  /// Messages oldest → newest.
  final List<MessageModel> messages;

  final int currentPage;
  final int lastPage;
  final bool isLoadingOlder;
  final bool isSending;

  /// Active multipart upload progress, in [0, 1]. Null when no upload
  /// is in flight.
  final double? uploadProgress;

  const MessagesState({
    this.conversation,
    this.messages = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.isLoadingOlder = false,
    this.isSending = false,
    this.uploadProgress,
  });

  bool get hasOlderPages => currentPage < lastPage;

  MessagesState copyWith({
    ConversationModel? conversation,
    List<MessageModel>? messages,
    int? currentPage,
    int? lastPage,
    bool? isLoadingOlder,
    bool? isSending,
    double? uploadProgress,
    bool clearUploadProgress = false,
  }) {
    return MessagesState(
      conversation: conversation ?? this.conversation,
      messages: messages ?? this.messages,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
      isSending: isSending ?? this.isSending,
      uploadProgress:
          clearUploadProgress ? null : (uploadProgress ?? this.uploadProgress),
    );
  }
}

/// Owns the open chat room. Auto-disposed so each navigation in/out
/// triggers a fresh fetch + WebSocket resubscribe; the list of
/// conversations stays mounted globally instead.
class MessagesNotifier
    extends AutoDisposeFamilyAsyncNotifier<MessagesState, String> {
  StreamSubscription<MessageModel>? _wsSub;

  /// Pseudo-UUID for optimistic message reconciliation. Avoids pulling
  /// in the `uuid` package for one client-side use.
  final Random _rand = Random();

  /// Cached integer ID of the current user. Resolved once in [build];
  /// the auth user can't change while this auto-disposed notifier is
  /// alive, so re-parsing per call is wasted work.
  int? _meId;

  String _newClientId() {
    final ts = DateTime.now().microsecondsSinceEpoch;
    final salt = _rand.nextInt(1 << 32).toRadixString(16);
    return 'opt-$ts-$salt';
  }

  @override
  Future<MessagesState> build(String uuid) async {
    ref.read(realtimeSessionProvider);
    _meId = ref.read(authStateProvider).currentUser?.idAsInt;
    debugPrint('[Chat] open conversation uuid=$uuid meId=$_meId');
    _attachConversationChannel(uuid);
    ref.onDispose(() {
      debugPrint('[Chat] dispose conversation uuid=$uuid');
      _disposeChannel();
    });

    final detail = await _fetchPage(uuid: uuid, page: 1);

    // Fire-and-forget: mark the conversation as read on the server and
    // clear the local unread badge. Awaiting would block first paint.
    _markReadInBackground(uuid);

    return detail;
  }

  Future<MessagesState> _fetchPage({
    required String uuid,
    required int page,
  }) async {
    final repo = ref.read(chatRepositoryProvider);
    final result = await repo.getConversation(uuid, page: page);
    return result.when(
      success: (detail) => MessagesState(
        conversation: detail.conversation,
        messages: _sortChronological(detail.messages.data),
        currentPage: detail.messages.meta.currentPage,
        lastPage: detail.messages.meta.lastPage,
      ),
      failure: (e) => throw e,
    );
  }

  /// Append the next page of OLDER messages. Page 1 is the newest, so
  /// each subsequent page adds older items that get prepended to the
  /// chronological list.
  Future<void> loadOlder() async {
    final current = state.valueOrNull;
    if (current == null) return;
    if (current.isLoadingOlder || !current.hasOlderPages) return;

    state = AsyncData(current.copyWith(isLoadingOlder: true));
    try {
      final repo = ref.read(chatRepositoryProvider);
      final result = await repo.getConversation(
        arg,
        page: current.currentPage + 1,
      );
      result.when(
        success: (detail) {
          final older = _sortChronological(detail.messages.data);
          // Dedupe: server pagination can overlap on boundary inserts.
          final existingIds = current.messages.map((m) => m.id).toSet();
          final merged = [
            ...older.where((m) => !existingIds.contains(m.id)),
            ...current.messages,
          ];
          state = AsyncData(
            current.copyWith(
              messages: merged,
              currentPage: detail.messages.meta.currentPage,
              lastPage: detail.messages.meta.lastPage,
              isLoadingOlder: false,
            ),
          );
        },
        failure: (_) {
          state = AsyncData(current.copyWith(isLoadingOlder: false));
        },
      );
    } catch (_) {
      state = AsyncData(current.copyWith(isLoadingOlder: false));
    }
  }

  // ─── send helpers (optimistic UI) ───────────────────────────────────

  Future<void> sendText(String body) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return;
    debugPrint('[Chat send] text uuid=$arg body="$trimmed"');

    await _sendWithOptimistic(
      build: (clientId, me) => MessageModel(
        id: 0,
        conversationId: state.valueOrNull?.conversation?.id ?? 0,
        senderId: me,
        body: trimmed,
        type: MessageType.text,
        createdAt: DateTime.now(),
        clientId: clientId,
        deliveryStatus: MessageDeliveryStatus.sending,
      ),
      call: () => ref.read(chatRepositoryProvider).sendTextMessage(
            conversationUuid: arg,
            body: trimmed,
          ),
    );
  }

  Future<void> sendImage(String imagePath) async {
    debugPrint('[Chat send] image uuid=$arg path=$imagePath');
    await _sendWithOptimistic(
      build: (clientId, me) => MessageModel(
        id: 0,
        conversationId: state.valueOrNull?.conversation?.id ?? 0,
        senderId: me,
        type: MessageType.image,
        imagePath: imagePath,
        createdAt: DateTime.now(),
        clientId: clientId,
        deliveryStatus: MessageDeliveryStatus.sending,
      ),
      call: () {
        _setUploadProgress(0);
        return ref.read(chatRepositoryProvider).sendImageMessage(
              conversationUuid: arg,
              imagePath: imagePath,
              onSendProgress: (sent, total) {
                if (total > 0) _setUploadProgress(sent / total);
              },
            );
      },
      onComplete: () => _setUploadProgress(null),
    );
  }

  Future<void> sendLocation({
    required double latitude,
    required double longitude,
  }) async {
    debugPrint('[Chat send] location uuid=$arg lat=$latitude lng=$longitude');
    await _sendWithOptimistic(
      build: (clientId, me) => MessageModel(
        id: 0,
        conversationId: state.valueOrNull?.conversation?.id ?? 0,
        senderId: me,
        type: MessageType.location,
        latitude: latitude,
        longitude: longitude,
        createdAt: DateTime.now(),
        clientId: clientId,
        deliveryStatus: MessageDeliveryStatus.sending,
      ),
      call: () => ref.read(chatRepositoryProvider).sendLocationMessage(
            conversationUuid: arg,
            latitude: latitude,
            longitude: longitude,
          ),
    );
  }

  /// Shared optimistic-send pipeline used by every variant. Builds a
  /// placeholder, appends it, kicks the REST call, then reconciles the
  /// placeholder against the server response.
  Future<void> _sendWithOptimistic({
    required MessageModel Function(String clientId, int me) build,
    required Future<Result<MessageModel>> Function() call,
    void Function()? onComplete,
  }) async {
    final me = _meId;
    if (me == null) return;

    final clientId = _newClientId();
    _appendOptimistic(build(clientId, me));
    final result = await call();
    onComplete?.call();
    _reconcileSend(clientId, result);
  }

  /// Apply a locally-known block state change. Keeps the open room's
  /// conversation header in sync with mutations originated elsewhere
  /// (info screen, actions sheet) so the read-only banner and avatar
  /// state update without a full refetch.
  void applyBlockState({required bool blockedByMe}) {
    final current = state.valueOrNull;
    if (current == null) return;
    final conv = current.conversation;
    if (conv == null) return;
    final updated = conv.copyWith(
      blockedByMe: blockedByMe,
      isBlocked: blockedByMe || conv.blockedByOther,
    );
    state = AsyncData(current.copyWith(conversation: updated));
  }

  // ─── read receipts ──────────────────────────────────────────────────

  Future<void> markAsRead() async {
    await _markReadInBackground(arg);
  }

  Future<void> _markReadInBackground(String uuid) async {
    final repo = ref.read(chatRepositoryProvider);
    final result = await repo.markAsRead(uuid);
    result.when(
      success: (_) {
        ref.read(conversationListProvider.notifier).markConversationRead(uuid);
      },
      failure: (_) {/* silent — best effort */},
    );
  }

  // ─── internal helpers ───────────────────────────────────────────────

  void _appendOptimistic(MessageModel msg) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        messages: [...current.messages, msg],
        isSending: true,
      ),
    );
  }

  void _setUploadProgress(double? progress) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        uploadProgress: progress,
        clearUploadProgress: progress == null,
      ),
    );
  }

  /// Replace the optimistic placeholder for [clientId] with the real
  /// message returned by the server (success) or mark it failed.
  void _reconcileSend(String clientId, Result<MessageModel> result) {
    final current = state.valueOrNull;
    if (current == null) return;

    final updated = <MessageModel>[];
    var matched = false;

    result.when(
      success: (real) {
        debugPrint('[Chat send] reconciled id=${real.id} type=${real.type} '
            'imagePath=${real.imagePath} body="${real.body}"');
        // Push the real message into the conversation list so the row's
        // preview and "last message at" refresh even though the server
        // won't broadcast the message back to the sender's own socket.
        ref
            .read(conversationListProvider.notifier)
            .applyOutgoingMessage(arg, real);
        for (final m in current.messages) {
          if (!matched && m.clientId == clientId) {
            matched = true;
            updated.add(
              real.copyWith(
                clearClientId: true,
                deliveryStatus: MessageDeliveryStatus.sent,
              ),
            );
          } else {
            updated.add(m);
          }
        }
      },
      failure: (_) {
        for (final m in current.messages) {
          if (!matched && m.clientId == clientId) {
            matched = true;
            updated
                .add(m.copyWith(deliveryStatus: MessageDeliveryStatus.failed));
          } else {
            updated.add(m);
          }
        }
      },
    );

    state = AsyncData(
      current.copyWith(
        messages: updated,
        isSending: false,
      ),
    );
  }

  // ─── WebSocket subscription ─────────────────────────────────────────

  void _attachConversationChannel(String uuid) {
    final realtime = ref.read(realtimeServiceProvider);
    debugPrint('[Chat WS] attach private-conversation.$uuid '
        '(realtime.isConnected=${realtime.isConnected} '
        'state=${realtime.connectionState})');
    _wsSub = realtime.subscribeToConversation(uuid).listen(
      (msg) {
        debugPrint('[Chat WS] RECEIVED on $uuid: id=${msg.id} '
            'senderId=${msg.senderId} body="${msg.body}" type=${msg.type} '
            'createdAt=${msg.createdAt}');
        _onIncomingMessage(msg);
      },
      onError: (e, st) {
        debugPrint('[Chat WS] stream error on conversation.$uuid: $e\n$st');
      },
      onDone: () {
        debugPrint('[Chat WS] stream done on conversation.$uuid');
      },
    );
  }

  void _disposeChannel() {
    final sub = _wsSub;
    if (sub == null) return;
    debugPrint('[Chat WS] detach private-conversation.$arg');
    sub.cancel();
    _wsSub = null;
  }

  /// Append a broadcast-delivered message. Skips messages we already
  /// have (REST round-tripped first) and messages from the current user
  /// (the optimistic copy already reflects them).
  void _onIncomingMessage(MessageModel msg) {
    final current = state.valueOrNull;
    if (current == null) {
      debugPrint('[Chat WS] drop incoming id=${msg.id}: state not ready');
      return;
    }

    if (msg.id != 0 && current.messages.any((m) => m.id == msg.id)) {
      debugPrint('[Chat WS] drop incoming id=${msg.id}: already in list');
      return;
    }
    if (_meId != null && msg.senderId == _meId) {
      debugPrint('[Chat WS] drop incoming id=${msg.id}: own message echo '
          '(senderId=${msg.senderId} == meId=$_meId)');
      return;
    }

    debugPrint('[Chat WS] APPEND id=${msg.id} senderId=${msg.senderId} '
        '(was ${current.messages.length} → ${current.messages.length + 1})');
    state = AsyncData(
      current.copyWith(messages: [...current.messages, msg]),
    );

    // The screen is open, so the new message is implicitly read.
    _markReadInBackground(arg);
  }

  List<MessageModel> _sortChronological(List<MessageModel> items) {
    final sorted = [...items];
    sorted.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return sorted;
  }
}

final messagesProvider = AsyncNotifierProvider.autoDispose
    .family<MessagesNotifier, MessagesState, String>(
  MessagesNotifier.new,
);
