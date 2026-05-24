import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../../features/auth/providers/auth_provider.dart';

/// Channel ID must match the meta-data in `AndroidManifest.xml`:
/// `com.google.firebase.messaging.default_notification_channel_id`.
/// Backend payloads without an explicit `channel_id` fall back to this
/// channel, so its name/importance dictates how system banners appear.
const String _androidChannelId = 'hirfli_default';
const String _androidChannelName = 'General notifications';
const String _androidChannelDescription =
    'Messages, service updates, and alerts from Hirfli.';

final FlutterLocalNotificationsPlugin _localNotifications =
    FlutterLocalNotificationsPlugin();

/// Top-level background handler. Must be a top-level / static function
/// and marked `@pragma('vm:entry-point')` so the Flutter engine can
/// spin it up in a headless isolate when the app is terminated.
///
/// Do NOT touch UI or Riverpod state here — this isolate is short-lived
/// and has no access to the app's widget tree. `firebase_messaging`
/// renders the system banner itself for `notification`-payload messages
/// in this state, so this handler is only useful for pre-processing
/// (e.g. incrementing a local unread counter for the next cold start).
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

/// Bootstraps Firebase + FCM + the local-notifications plugin once per
/// app launch. Safe to call at the top of `main()` before `runApp()`.
/// Returns true when the full pipeline initialised, false when push
/// was disabled via [AppConfig.pushEnabled] or initialisation failed.
Future<bool> initializePushNotifications() async {
  if (!AppConfig.pushEnabled) {
    debugPrint('[push] disabled via AppConfig.pushEnabled');
    return false;
  }
  try {
    await Firebase.initializeApp();
    debugPrint('[push] Firebase.initializeApp ok');
  } catch (e, st) {
    debugPrint('[push] Firebase.initializeApp FAILED: $e\n$st');
    debugPrint('[push] → check that android/app/google-services.json exists'
        ' and the package name inside matches the build.gradle applicationId');
    return false;
  }

  // Register the background handler BEFORE requesting permission so no
  // message arriving during the permission prompt slips through unhandled.
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // iOS surfaces banners itself when the app is in the foreground via
  // these options; Android still needs `flutter_local_notifications`
  // because Android's `onMessage` never renders anything on its own.
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

  await _initLocalNotifications();

  final settings = await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );
  debugPrint('[push] permission status: ${settings.authorizationStatus}');

  try {
    final token = await FirebaseMessaging.instance.getToken();
    final preview = token == null
        ? 'null'
        : (token.length > 12 ? '${token.substring(0, 12)}…' : token);
    debugPrint('[push] warm-up token: $preview');
  } catch (e) {
    debugPrint('[push] warm-up getToken failed: $e');
  }

  return true;
}

Future<void> _initLocalNotifications() async {
  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  const darwinInit = DarwinInitializationSettings();
  await _localNotifications.initialize(
    const InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
    ),
    // Fires when the user taps a locally-rendered notification. Routing
    // is delegated through a top-level function so this file does not
    // hold any UI-layer references.
    onDidReceiveNotificationResponse: _onLocalNotificationTap,
  );

  // Create the Android channel eagerly so the first foreground message
  // has somewhere to go. Re-creating with the same ID is a no-op.
  const channel = AndroidNotificationChannel(
    _androidChannelId,
    _androidChannelName,
    description: _androidChannelDescription,
    importance: Importance.high,
  );
  await _localNotifications
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);
}

void _onLocalNotificationTap(NotificationResponse response) {
  // The Firebase `RemoteMessage.data` payload was stringified and passed
  // through as `payload` when we called `show(...)`. Parse + route here
  // once deep linking is wired.
  debugPrint('[push] local notification tapped: ${response.payload}');
}

/// Wires FCM event streams into the app once Riverpod is up. Mount from
/// a widget that lives for the whole session (see `_SessionBootstrap`).
class PushNotificationsBridge {
  PushNotificationsBridge(this._ref);

  final Ref _ref;

  late final _onTokenRefreshSub =
      FirebaseMessaging.instance.onTokenRefresh.listen(_handleTokenRefresh);
  late final _onMessageSub =
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
  late final _onOpenedAppSub =
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

  Future<void> start() async {
    _onTokenRefreshSub;
    _onMessageSub;
    _onOpenedAppSub;

    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) _handleNotificationTap(initial);
  }

  Future<void> dispose() async {
    await _onTokenRefreshSub.cancel();
    await _onMessageSub.cancel();
    await _onOpenedAppSub.cancel();
  }

  void _handleTokenRefresh(String newToken) {
    unawaited(
      _ref.read(authControllerProvider.notifier).registerDeviceIfLoggedIn(),
    );
  }

  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('[push] foreground: ${message.messageId} ${message.data}');

    // Read title/body from either the explicit `notification` payload
    // (set by Firebase Console test sends) or from `data.title` /
    // `data.body` (what a `data`-only payload looks like). Either way,
    // if there's nothing to show we still forward to the in-app listener.
    final notif = message.notification;
    final title = notif?.title ??
        (message.data['title'] as String?) ??
        (message.data['notification_title'] as String?);
    final body = notif?.body ??
        (message.data['body'] as String?) ??
        (message.data['notification_body'] as String?);
    if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
      return;
    }

    final androidDetails = AndroidNotificationDetails(
      _androidChannelId,
      _androidChannelName,
      channelDescription: _androidChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      // Use the launcher icon as a placeholder — replace with a white
      // silhouette drawable for a proper status-bar icon.
      icon: notif?.android?.smallIcon ?? '@mipmap/ic_launcher',
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Message ID isn't a stable integer — hash it so repeated messages
    // don't stomp each other in the tray. Falling back to a timestamp
    // guarantees uniqueness when `messageId` is null.
    final id = message.messageId?.hashCode ??
        DateTime.now().millisecondsSinceEpoch.remainder(1 << 31);

    _localNotifications.show(
      id,
      title,
      body,
      details,
      // Stringify the data payload so the tap handler can route on it.
      payload: message.data.isEmpty ? null : message.data.toString(),
    );
  }

  void _handleNotificationTap(RemoteMessage message) {
    debugPrint('[push] opened: ${message.data}');
    // TODO: route on data.type per the push integration brief.
  }
}

final pushNotificationsBridgeProvider = Provider<PushNotificationsBridge>(
  (ref) {
    final bridge = PushNotificationsBridge(ref);
    ref.onDispose(() => unawaited(bridge.dispose()));
    unawaited(bridge.start());
    return bridge;
  },
);
