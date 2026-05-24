import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the device currently has a network route (Wi-Fi, mobile, etc.).
/// This does NOT guarantee internet reachability — only that the OS reports
/// a connected transport. Pair with the API layer's [NetworkException] for
/// actual server-reachability feedback.
///
/// The provider is `keepAlive` so it survives screen transitions and can
/// be watched from the app shell's offline banner without re-subscribing.
final connectivityProvider =
    StreamNotifierProvider<ConnectivityNotifier, bool>(ConnectivityNotifier.new);

class ConnectivityNotifier extends StreamNotifier<bool> {
  @override
  Stream<bool> build() async* {
    final connectivity = Connectivity();

    // Seed with current state.
    final initial = await connectivity.checkConnectivity();
    yield _isOnline(initial);

    // Then listen for changes.
    await for (final result in connectivity.onConnectivityChanged) {
      yield _isOnline(result);
    }
  }

  static bool _isOnline(List<ConnectivityResult> results) {
    if (results.isEmpty) return false;
    return results.any((r) => r != ConnectivityResult.none);
  }
}

/// Convenience selector — `ref.watch(isOnlineProvider)` returns a simple bool.
/// Defaults to `true` while the stream hasn't emitted yet (optimistic).
final isOnlineProvider = Provider<bool>((ref) {
  return ref.watch(connectivityProvider).valueOrNull ?? true;
});
