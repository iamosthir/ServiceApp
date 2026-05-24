import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../auth/auth_state.dart';
import 'realtime_service.dart';

/// Exposes the current [RealtimeConnectionState] to the widget tree.
/// Widgets can watch this to show "Reconnecting…" / "Connection lost"
/// banners without touching the raw [RealtimeService].
final realtimeConnectionStateProvider = StateProvider<RealtimeConnectionState>(
  (ref) => RealtimeConnectionState.disconnected,
);

/// Singleton [RealtimeService]. Lifecycle is bound to
/// [authStateProvider] by [realtimeSessionProvider] below — never
/// construct a [RealtimeService] manually from feature code.
final realtimeServiceProvider = Provider<RealtimeService>((ref) {
  final dio = ref.watch(dioProvider);
  final service = RealtimeService(dio: dio);
  service.onConnectionStateChanged = (state) {
    // Defer to a microtask so we never write to another provider while
    // a provider is still building — Riverpod forbids that. The
    // callback can fire synchronously from inside `connect()`, which
    // runs during `realtimeSessionProvider`'s build.
    Future.microtask(() {
      ref.read(realtimeConnectionStateProvider.notifier).state = state;
    });
  };
  ref.onDispose(service.disconnect);
  return service;
});

/// Connection lifecycle controller. Watching this from the app shell
/// keeps the WebSocket session in sync with auth state:
///
///   - User logs in  → connect with the new bearer token
///   - User logs out → disconnect, clear handlers
///   - Token rotates → re-bind the authorizer to the new token
///
/// Returns `void` because feature code never reads the value — it just
/// needs to stay alive somewhere in the widget tree.
final realtimeSessionProvider = Provider<void>((ref) {
  final service = ref.watch(realtimeServiceProvider);
  final token = ref.watch(authStateProvider.select((s) => s.token));

  // Schedule connect/disconnect on a microtask so the synchronous
  // `_setConnectionState(connecting)` call inside `connect()` runs
  // *after* this provider finishes building.
  if (token != null && token.isNotEmpty) {
    Future.microtask(() => service.connect(bearerToken: token));
  } else {
    Future.microtask(() => service.disconnect());
  }

  ref.onDispose(() {
    service.disconnect();
  });
});
