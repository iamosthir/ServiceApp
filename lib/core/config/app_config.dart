/// Single source of truth for third-party API keys and service IDs that
/// the app embeds at build time (Firebase, Google Maps, analytics,
/// payment gateways, etc.).
///
/// REST base URLs and WebSocket endpoints live in `api_config.dart` —
/// this file is reserved for vendor credentials so a credential rotation
/// is a one-file change.
///
/// Flavor / CI override:
///   pass `--dart-define=KEY=value` at build time. Every getter below
///   reads its value from `String.fromEnvironment`, falling back to the
///   hard-coded default so local development still works without any
///   extra flags.
///
/// NEVER commit real production keys here. Use `--dart-define` or a
/// `.env`-driven generator for release builds.
class AppConfig {
  AppConfig._();

  // ─── Firebase / FCM ─────────────────────────────────────────────────
  //
  // Firebase is configured via `flutter_core` + the platform-specific
  // service files (`google-services.json` / `GoogleService-Info.plist`).
  // Those files contain every key `FirebaseMessaging` needs at runtime,
  // so most apps do NOT need to hard-code keys here.
  //
  // Exposed below are the optional overrides that `flutterfire configure`
  // writes into `firebase_options.dart`. Keep them here only if you
  // intend to skip `firebase_options.dart` and pass values via
  // `--dart-define` in CI.

  static const String firebaseWebApiKey = String.fromEnvironment(
    'FIREBASE_WEB_API_KEY',
    defaultValue: '',
  );

  static const String firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: '',
  );

  static const String firebaseMessagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
    defaultValue: '',
  );

  /// iOS-only: APNs environment. Set to `'production'` for TestFlight /
  /// App Store builds, `'sandbox'` for local debug. Firebase picks the
  /// right one automatically when the capability is enabled in Xcode,
  /// so this is only needed if you override it at runtime.
  static const String apnsEnvironment = String.fromEnvironment(
    'APNS_ENVIRONMENT',
    defaultValue: 'sandbox',
  );

  // ─── Google Maps ────────────────────────────────────────────────────
  //
  // The map SDK reads its key from the native manifests, NOT from Dart
  // — Android: `android/app/src/main/AndroidManifest.xml`
  //   `<meta-data android:name="com.google.android.geo.API_KEY" .../>`
  // — iOS: `ios/Runner/AppDelegate.swift`
  //   `GMSServices.provideAPIKey("…")`
  //
  // Expose the key here so app-level code (Places / Geocoding HTTP APIs)
  // can reuse the same value. Keep the manifest entries in sync.
  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: 'AIzaSyCQnDPUJAgvlJgG5J7RP-wwe91qQ_UrKFM',
  );

  // ─── Sentry / Analytics (placeholders) ──────────────────────────────
  static const String sentryDsn = String.fromEnvironment(
    'SENTRY_DSN',
    defaultValue: '',
  );

  // ─── Feature flags ──────────────────────────────────────────────────
  /// When false, the FCM pipeline is skipped entirely — useful for
  /// integration tests or CI jobs where Firebase isn't provisioned.
  static const bool pushEnabled = bool.fromEnvironment(
    'PUSH_ENABLED',
    defaultValue: true,
  );
}
