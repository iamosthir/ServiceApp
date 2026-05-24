import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';

/// Reads the current Firebase Cloud Messaging registration token, or
/// returns `null` when push messaging is not wired up yet (web sandbox,
/// emulator without Google Play Services, user denied permission, etc.).
///
/// The auth flow calls this after sign-in/register so the backend can
/// bind the new session to a device for push delivery.
abstract class FcmTokenReader {
  Future<String?> getToken();
}

/// Production implementation — asks [FirebaseMessaging] for the
/// registration token, with a short retry loop because on cold start
/// the token sometimes isn't ready on the very first call (FCM
/// initialises asynchronously after `Firebase.initializeApp`). Without
/// the retry, the first login after a fresh launch would silently drop
/// the device fields and the backend would never persist a row.
class FirebaseFcmTokenReader implements FcmTokenReader {
  const FirebaseFcmTokenReader({
    this.maxAttempts = 4,
    this.retryDelay = const Duration(milliseconds: 500),
  });

  final int maxAttempts;
  final Duration retryDelay;

  @override
  Future<String?> getToken() async {
    if (!AppConfig.pushEnabled) {
      debugPrint('[fcm] push disabled by AppConfig — skipping getToken');
      return null;
    }
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final token = await FirebaseMessaging.instance.getToken();
        if (token != null && token.isNotEmpty) {
          // Log the full token in debug builds so it can be copied into
          // Firebase Console → Cloud Messaging → "Send test message".
          // Release builds only log a preview (last 12 chars suffice for
          // correlating with backend rows).
          if (kDebugMode) {
            debugPrint('[fcm] FULL_TOKEN (copy for Firebase Console test):');
            // Break into 100-char chunks — `adb logcat` truncates long lines.
            for (var i = 0; i < token.length; i += 100) {
              final end = (i + 100 < token.length) ? i + 100 : token.length;
              debugPrint('[fcm] $i: ${token.substring(i, end)}');
            }
          }
          final preview =
              token.length > 12 ? '${token.substring(0, 12)}…' : token;
          debugPrint(
              '[fcm] getToken ok (attempt $attempt): $preview (${token.length} chars)');
          return token;
        }
        debugPrint('[fcm] getToken returned null (attempt $attempt)');
      } catch (e, st) {
        debugPrint('[fcm] getToken threw (attempt $attempt): $e');
        if (attempt == maxAttempts) {
          debugPrintStack(stackTrace: st, label: '[fcm]');
        }
      }
      if (attempt < maxAttempts) {
        await Future<void>.delayed(retryDelay);
      }
    }
    return null;
  }
}

/// Null reader used by tests and by platforms where push is not
/// available (desktop, web without a VAPID key, etc.).
class NullFcmTokenReader implements FcmTokenReader {
  const NullFcmTokenReader();

  @override
  Future<String?> getToken() async => null;
}

final fcmTokenReaderProvider = Provider<FcmTokenReader>(
  (ref) => const FirebaseFcmTokenReader(),
);
