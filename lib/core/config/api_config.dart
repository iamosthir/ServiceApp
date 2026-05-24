/// Centralised API location config. Per CLAUDE.md, only this file
/// changes between local / staging / production. Domain → image hosting,
/// `baseUrl` → all REST calls.
class ApiConfig {
  ApiConfig._();

  static const String domain = 'https://khadmitk.teknoiq.com';
  static const String apiVersion = '/api/v1';
  static const String baseUrl = '$domain$apiVersion';

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  // ─── Pusher Channels ────────────────────────────────────────────────
  // The Laravel backend has `BROADCAST_CONNECTION=pusher`. Private
  // channels are authorised via the standard `/broadcasting/auth` route
  // on the main API domain, signed by the server with the Pusher app
  // secret. The app key + cluster below are PUBLIC values — safe to ship
  // in the binary. The Pusher app secret must NEVER reach the client.
  //
  // To rotate to a different Pusher project, change these two constants
  // (and the matching server-side credentials) — nothing else.
  static const String pusherAppKey = 'f1ebbdf30c6c50a936fb';
  static const String pusherAppCluster = 'ap1';
  static const String broadcastAuthUrl = '$domain/api/broadcasting/auth';

  /// Builds an absolute media URL from a relative `/storage/...` path
  /// returned by the API. Returns an empty string when [path] is null
  /// or empty so widgets can guard with `if (url.isNotEmpty)`.
  static String imageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    final separator = path.startsWith('/') ? '' : '/';
    return '$domain$separator$path';
  }
}
