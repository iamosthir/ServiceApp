import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

import '../config/api_config.dart';
import '../../features/chat/data/models/message_model.dart';
import '../../features/tracking/data/models/tracking_models.dart';
import 'ws_events.dart';

/// Connection lifecycle exposed to UI layers so they can render
/// banners like "Reconnecting…" / "Connection lost". Mirrors the same
/// states the legacy [EchoClient] surfaced so the existing
/// `_AppOverlays` banner code keeps working unchanged.
enum RealtimeConnectionState {
  disconnected,
  connecting,
  connected,
  reconnecting,
  failed,
}

/// Tagged union surfaced by [RealtimeService.subscribeToUserChannel].
/// The `private-user.{id}` channel multiplexes three different event
/// names — exposing the raw payload alongside the event name lets the
/// caller route to whichever piece of state needs to update without
/// us baking a half-dozen typed subclasses for what's effectively a
/// pass-through.
class ServiceRequestEvent {
  /// One of [WsEvents.serviceRequestCreated],
  /// [WsEvents.serviceRequestStatusChanged],
  /// [WsEvents.professionalArrived].
  final String eventName;

  /// Raw broadcast payload — already the shape of
  /// `ServiceRequestResource`, ready to feed into existing models.
  final Map<String, dynamic> data;

  const ServiceRequestEvent({required this.eventName, required this.data});
}

/// Singleton that owns the [PusherChannelsFlutter] client lifecycle.
///
/// The legacy [EchoClient] talked the Pusher protocol directly to a
/// Laravel Reverb server. The backend has since switched to
/// `BROADCAST_CONNECTION=pusher`, so this service swaps the transport
/// for the official native plugin while keeping every channel name,
/// event name, and payload shape identical — only the SDK changes.
///
/// Lifecycle is managed by `realtimeSessionProvider`:
///   - [connect] is called after a successful login, with the Sanctum
///     bearer token used to sign `/api/broadcasting/auth`.
///   - [disconnect] is called on logout, on long-paused backgrounds,
///     and on widget disposal.
///   - Calling [connect] again with a fresh token rotates the auth
///     header without tearing the singleton down.
class RealtimeService {
  RealtimeService({required this.dio});

  final Dio dio;

  PusherChannelsFlutter? _pusher;
  bool _initialized = false;

  /// Captured by the [PusherChannelsFlutter.onAuthorizer] closure on
  /// every channel-auth request, so token rotations during a session
  /// are picked up without having to re-call [PusherChannelsFlutter.init].
  String? _bearerToken;

  /// `private-{name}` → reference count of active stream subscribers.
  /// We subscribe to the underlying channel on the first reference and
  /// unsubscribe when the count hits zero, so two providers watching
  /// the same channel share a single Pusher subscription.
  final Map<String, int> _channelRefCount = {};

  /// `private-{name}` → `eventName` → list of broadcast handlers.
  /// Routed from the global [PusherChannelsFlutter.onEvent] callback
  /// on every incoming frame.
  final Map<String, Map<String, List<_BroadcastHandler>>> _handlers = {};

  RealtimeConnectionState _connectionState =
      RealtimeConnectionState.disconnected;

  /// Fires whenever the connection lifecycle changes — wired up by
  /// `realtimeSessionProvider` to push into a `StateProvider` for the
  /// UI banners.
  void Function(RealtimeConnectionState state)? onConnectionStateChanged;

  RealtimeConnectionState get connectionState => _connectionState;
  bool get isConnected => _connectionState == RealtimeConnectionState.connected;

  PusherChannelsFlutter get _client {
    return _pusher ??= PusherChannelsFlutter.getInstance();
  }

  // ─── lifecycle ────────────────────────────────────────────────────────

  /// Initialise the underlying plugin once and open the WebSocket.
  ///
  /// Calling [connect] again after a successful login simply updates
  /// the bearer token used by [PusherChannelsFlutter.onAuthorizer] —
  /// the native plugin keeps the existing socket and re-runs auth on
  /// the next subscribe attempt.
  Future<void> connect({required String bearerToken}) async {
    _bearerToken = bearerToken;

    if (_initialized) {
      // Already bootstrapped: just make sure the socket is up. The
      // updated token will be used the next time onAuthorizer fires.
      try {
        await _client.connect();
      } catch (e) {
        debugPrint('[Realtime] reconnect threw: $e');
      }
      return;
    }

    debugPrint('[Realtime] init key="${ApiConfig.pusherAppKey}" '
        'cluster="${ApiConfig.pusherAppCluster}" '
        'authUrl=${ApiConfig.broadcastAuthUrl} tokenLen=${bearerToken.length}');
    _setConnectionState(RealtimeConnectionState.connecting);
    try {
      await _client.init(
        apiKey: ApiConfig.pusherAppKey,
        cluster: ApiConfig.pusherAppCluster,
        // Default is true — leave TLS on so we never speak plaintext.
        useTLS: true,
        onConnectionStateChange: _onConnectionStateChange,
        onError: (message, code, e) {
          debugPrint('[Realtime] !!! ERROR code=$code msg=$message err=$e');
        },
        onEvent: _onEvent,
        onSubscriptionSucceeded: (channelName, data) {
          debugPrint('[Realtime] subscription_succeeded → $channelName');
        },
        onSubscriptionError: (message, e) {
          // Most common cause: /api/broadcasting/auth returned a non-200
          // or a body the SDK couldn't parse. Surface enough detail to
          // diagnose without scraping native logs.
          debugPrint('[Realtime] subscription_error: $message ($e)');
        },
        onAuthorizer: _authorize,
      );
      _initialized = true;
      await _client.connect();
    } catch (e) {
      debugPrint('[Realtime] init/connect failed: $e');
      _setConnectionState(RealtimeConnectionState.failed);
      rethrow;
    }
  }

  /// Tear the socket down without forgetting bound handlers — the
  /// service may be reused after a [connect] with a new token. Use
  /// when the user logs out or the app pauses for an extended period.
  Future<void> disconnect() async {
    _bearerToken = null;
    final pusher = _pusher;
    if (pusher == null) return;
    try {
      // Pull the channels we know about so they get re-subscribed cleanly
      // when the next connect comes in (the plugin auto-resubscribes,
      // but only for channels we explicitly call `subscribe` on again).
      for (final channelName in _channelRefCount.keys.toList()) {
        try {
          await pusher.unsubscribe(channelName: channelName);
        } catch (_) {/* best effort */}
      }
      await pusher.disconnect();
    } catch (e) {
      debugPrint('[Realtime] disconnect threw: $e');
    }
    _setConnectionState(RealtimeConnectionState.disconnected);
  }

  // ─── public typed subscriptions ───────────────────────────────────────

  /// Stream of `professional.location-updated` events on
  /// `private-service-request.{uuid}`. Used by the customer's live
  /// tracking screen to drive the moving map pin.
  Stream<LocationUpdate> subscribeToServiceRequest(String uuid) {
    return _bind(
      channelName: 'private-service-request.$uuid',
      eventName: WsEvents.professionalLocationUpdated,
      parse: LocationUpdate.fromBroadcast,
    );
  }

  /// Stream of `message.sent` events on `private-conversation.{uuid}`.
  /// Used by the chat room screen to append incoming messages without
  /// a manual refresh.
  Stream<MessageModel> subscribeToConversation(String uuid) {
    return _bind(
      channelName: 'private-conversation.$uuid',
      eventName: WsEvents.messageSent,
      parse: MessageModel.fromBroadcast,
    );
  }

  /// Stream of every event broadcast on `private-user.{userId}` —
  /// `service-request.created`, `service-request.status-changed`, and
  /// `professional.arrived`. The caller switches on
  /// [ServiceRequestEvent.eventName] to route to the right reducer.
  Stream<ServiceRequestEvent> subscribeToUserChannel(int userId) {
    final channelName = 'private-user.$userId';
    final controller = StreamController<ServiceRequestEvent>.broadcast();
    final events = [
      WsEvents.serviceRequestCreated,
      WsEvents.serviceRequestStatusChanged,
      WsEvents.professionalArrived,
    ];

    final disposers = <VoidCallback>[];
    for (final eventName in events) {
      final disposer = _bindRaw(
        channelName: channelName,
        eventName: eventName,
        handler: (data) {
          if (controller.isClosed) return;
          controller.add(
            ServiceRequestEvent(eventName: eventName, data: data),
          );
        },
      );
      disposers.add(disposer);
    }

    controller.onCancel = () async {
      for (final dispose in disposers) {
        dispose();
      }
      await controller.close();
    };
    return controller.stream;
  }

  Future<void> unsubscribeFromServiceRequest(String uuid) =>
      _detachChannel('private-service-request.$uuid');

  Future<void> unsubscribeFromConversation(String uuid) =>
      _detachChannel('private-conversation.$uuid');

  Future<void> unsubscribeFromUserChannel(int userId) =>
      _detachChannel('private-user.$userId');

  // ─── auxiliary streams (existing behaviour preservation) ─────────────

  /// `service-request.status-changed` on `private-service-request.{uuid}`.
  /// Backend broadcasts status to both the user channel and the request
  /// channel; the live tracking screen listens here so the status chip
  /// updates instantly without waiting for a `private-user` round-trip.
  Stream<ServiceRequestStatusChange> serviceRequestStatusStream(String uuid) {
    return _bind(
      channelName: 'private-service-request.$uuid',
      eventName: WsEvents.serviceRequestStatusChanged,
      parse: ServiceRequestStatusChange.fromBroadcast,
    );
  }

  /// `professional.arrived` on `private-service-request.{uuid}` — fires
  /// once when the professional confirms arrival; the customer screen
  /// shows a one-shot dialog.
  Stream<ProfessionalArrivalEvent> serviceRequestArrivalStream(String uuid) {
    return _bind(
      channelName: 'private-service-request.$uuid',
      eventName: WsEvents.professionalArrived,
      parse: ProfessionalArrivalEvent.fromBroadcast,
    );
  }

  // ─── plumbing ─────────────────────────────────────────────────────────

  /// Bind a typed parser to a single (channel, event) pair. The returned
  /// stream is single-subscriber; canceling it detaches the handler and
  /// unsubscribes from the channel when no other listeners remain.
  Stream<T> _bind<T>({
    required String channelName,
    required String eventName,
    required T Function(Map<String, dynamic> data) parse,
  }) {
    final controller = StreamController<T>();
    late final VoidCallback dispose;
    dispose = _bindRaw(
      channelName: channelName,
      eventName: eventName,
      handler: (data) {
        if (controller.isClosed) return;
        try {
          controller.add(parse(data));
        } catch (e, st) {
          debugPrint('[Realtime] parse failed for $eventName on '
              '$channelName: $e\n$st');
        }
      },
    );

    controller.onCancel = () async {
      dispose();
      await controller.close();
    };
    return controller.stream;
  }

  /// Lower-level handler binding shared by every typed stream.
  /// Returns a disposer the caller must invoke when it loses interest.
  VoidCallback _bindRaw({
    required String channelName,
    required String eventName,
    required void Function(Map<String, dynamic> data) handler,
  }) {
    final wrapped = _BroadcastHandler(handler);
    final byEvent = _handlers.putIfAbsent(channelName, () => {});
    final list = byEvent.putIfAbsent(eventName, () => []);
    list.add(wrapped);

    final newRef = (_channelRefCount[channelName] ?? 0) + 1;
    _channelRefCount[channelName] = newRef;
    if (newRef == 1) {
      _subscribe(channelName);
    }

    return () {
      final list = _handlers[channelName]?[eventName];
      if (list == null) return;
      list.remove(wrapped);
      if (list.isEmpty) _handlers[channelName]?.remove(eventName);
      if (_handlers[channelName]?.isEmpty == true) {
        _handlers.remove(channelName);
      }

      final remaining = (_channelRefCount[channelName] ?? 1) - 1;
      if (remaining <= 0) {
        _channelRefCount.remove(channelName);
        _unsubscribe(channelName);
      } else {
        _channelRefCount[channelName] = remaining;
      }
    };
  }

  Future<void> _subscribe(String channelName) async {
    final pusher = _pusher;
    if (pusher == null) {
      debugPrint('[Realtime] subscribe skipped: not initialised yet '
          '(channel=$channelName)');
      return;
    }
    try {
      debugPrint('[Realtime] subscribe → $channelName');
      await pusher.subscribe(channelName: channelName);
    } catch (e) {
      debugPrint('[Realtime] subscribe failed for $channelName: $e');
    }
  }

  Future<void> _unsubscribe(String channelName) async {
    final pusher = _pusher;
    if (pusher == null) return;
    try {
      debugPrint('[Realtime] unsubscribe ← $channelName');
      await pusher.unsubscribe(channelName: channelName);
    } catch (e) {
      debugPrint('[Realtime] unsubscribe failed for $channelName: $e');
    }
  }

  Future<void> _detachChannel(String channelName) async {
    _handlers.remove(channelName);
    _channelRefCount.remove(channelName);
    await _unsubscribe(channelName);
  }

  // ─── plugin callbacks ─────────────────────────────────────────────────

  void _onConnectionStateChange(dynamic currentState, dynamic previousState) {
    final state = (currentState ?? '').toString().toUpperCase();
    debugPrint('[Realtime] === connection $previousState → $currentState ===');
    switch (state) {
      case 'CONNECTED':
        _setConnectionState(RealtimeConnectionState.connected);
        break;
      case 'CONNECTING':
        _setConnectionState(RealtimeConnectionState.connecting);
        break;
      case 'RECONNECTING':
        _setConnectionState(RealtimeConnectionState.reconnecting);
        break;
      case 'DISCONNECTED':
        _setConnectionState(RealtimeConnectionState.disconnected);
        break;
      default:
        // UNAVAILABLE / FAILED → surface as failed so the banner shows.
        _setConnectionState(RealtimeConnectionState.failed);
    }
  }

  void _onEvent(PusherEvent event) {
    final channelName = event.channelName;
    final eventName = event.eventName;
    if (channelName.isEmpty || eventName.isEmpty) return;

    // Pusher internal events surface here too — e.g.
    // `pusher_internal:subscription_succeeded`. Skip them; the plugin
    // handles bookkeeping internally.
    if (eventName.startsWith('pusher:') ||
        eventName.startsWith('pusher_internal:')) {
      return;
    }

    final byEvent = _handlers[channelName];
    if (byEvent == null) {
      debugPrint('[Realtime] ← $channelName / $eventName (NO LISTENERS for '
          'channel — known channels: ${_handlers.keys.toList()})');
      return;
    }

    // Laravel emits `broadcastAs()` names with a leading dot on the wire
    // (e.g. `.message.sent`). The plugin strips that for us, but be
    // defensive against future versions / wire-level differences.
    final normalized =
        eventName.startsWith('.') ? eventName.substring(1) : eventName;
    final handlers = byEvent[normalized] ?? byEvent[eventName];
    if (handlers == null || handlers.isEmpty) {
      debugPrint('[Realtime] ← $channelName / $normalized (no handler bound — '
          'bound events on this channel: ${byEvent.keys.toList()})');
      return;
    }

    final data = _decodeData(event.data);
    debugPrint('[Realtime] ← $channelName / $normalized data=$data');
    for (final h in List.of(handlers)) {
      try {
        h.handler(data);
      } catch (e, st) {
        debugPrint('[Realtime] handler threw: $e\n$st');
      }
    }
  }

  /// Pusher events arrive with [PusherEvent.data] as a JSON string
  /// (occasionally already-decoded on some platforms). Normalise to
  /// `Map<String, dynamic>` so callers don't need to know.
  Map<String, dynamic> _decodeData(dynamic raw) {
    if (raw == null) return const {};
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    if (raw is String) {
      if (raw.isEmpty) return const {};
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) return decoded;
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {/* fallthrough */}
    }
    return const {};
  }

  /// Pusher's [PusherChannelsFlutter.onAuthorizer] hook. Posts to
  /// `/api/broadcasting/auth` with the Sanctum bearer token so the
  /// server can sign the private-channel subscription. Reuses the
  /// app's shared [Dio] so logging / retry / `Accept-Language` headers
  /// stay consistent with the REST surface.
  ///
  /// Returns `Map<String, String>` because the underlying MethodChannel
  /// codec on Android/iOS rejects mixed-typed maps for this hook — a
  /// numeric value (e.g. an `expires_in` field) would silently fail and
  /// the subscription would hang.
  Future<Map<String, String>?> _authorize(
    String channelName,
    String socketId,
    dynamic options,
  ) async {
    final token = _bearerToken;
    if (token == null || token.isEmpty) {
      debugPrint('[Realtime] auth skipped for $channelName: no token');
      return null;
    }
    debugPrint('[Realtime] auth → $channelName socket=$socketId');
    try {
      final response = await dio.post<dynamic>(
        ApiConfig.broadcastAuthUrl,
        data: {
          'socket_id': socketId,
          'channel_name': channelName,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
          contentType: Headers.formUrlEncodedContentType,
        ),
      );
      final body = _coerceMap(response.data);
      if (body == null) {
        debugPrint('[Realtime] auth response not a map for $channelName: '
            '${response.data}');
        return null;
      }
      // Laravel sometimes wraps the payload as `{ data: { auth: "..." } }`
      // depending on resource decoration; unwrap so the SDK finds the
      // `auth` field at the top level.
      final unwrapped =
          body['auth'] == null && body['data'] is Map ? _coerceMap(body['data']) ?? body : body;

      if (unwrapped['auth'] == null) {
        debugPrint('[Realtime] auth response missing "auth" key for '
            '$channelName: $unwrapped');
        return null;
      }

      final stringified = <String, String>{};
      unwrapped.forEach((k, v) {
        if (v == null) return;
        stringified[k] = v is String ? v : jsonEncode(v);
      });
      debugPrint('[Realtime] auth ok $channelName '
          '(keys=${stringified.keys.toList()})');
      return stringified;
    } on DioException catch (e) {
      debugPrint('[Realtime] auth POST failed for $channelName: '
          'status=${e.response?.statusCode} body=${e.response?.data} '
          'message=${e.message}');
      return null;
    } catch (e) {
      debugPrint('[Realtime] auth POST threw for $channelName: $e');
      return null;
    }
  }

  Map<String, dynamic>? _coerceMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    if (value is String && value.isNotEmpty) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {/* fallthrough */}
    }
    return null;
  }

  void _setConnectionState(RealtimeConnectionState newState) {
    if (_connectionState == newState) return;
    _connectionState = newState;
    onConnectionStateChanged?.call(newState);
  }
}

/// Wrapper class instead of a raw Function so identity-based removal
/// works even when two callers register what looks like the same
/// handler (closures aren't reliably equal across creations).
class _BroadcastHandler {
  _BroadcastHandler(this.handler);
  final void Function(Map<String, dynamic> data) handler;
}
