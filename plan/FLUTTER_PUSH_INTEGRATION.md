# Flutter Push Integration Brief — HirfliApp

**Audience:** the Android Studio / Flutter coding agent.
**Goal:** wire the Flutter app into the Laravel API's push-notification system so each device is tracked independently, survives token rotation, and is cleaned up on logout.

You do **not** need to change anything on the backend — that work is already done. This document describes the contract the Flutter app must honor.

---

## 1. Dependencies to add

Add to `pubspec.yaml`:

```yaml
dependencies:
  firebase_core: ^3.6.0
  firebase_messaging: ^15.1.3
  flutter_secure_storage: ^9.2.2   # to persist device_id
  uuid: ^4.5.1                     # to generate device_id
  device_info_plus: ^10.1.2        # to report platform reliably
```

Run:
- `flutterfire configure` (generate `firebase_options.dart`)
- Android: add `google-services.json` under `android/app/`
- iOS: add `GoogleService-Info.plist` and enable Push Notifications capability in Xcode

---

## 2. Concept you must implement — `device_id`

The backend tracks pushes **per device**, not per user. Each install of the app must generate a **stable UUID once**, persist it in secure storage, and send it on every relevant request.

```dart
// lib/services/device_id_service.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

class DeviceIdService {
  static const _key = 'hirfli.device_id';
  final _storage = const FlutterSecureStorage();

  Future<String> getOrCreate() async {
    var id = await _storage.read(key: _key);
    if (id == null) {
      id = const Uuid().v4();
      await _storage.write(key: _key, value: id);
    }
    return id;
  }
}
```

Rules:
- **Generate once**, keep forever on the install.
- A fresh install gets a new UUID — that is correct.
- Never regenerate on login/logout.

---

## 3. Platform string

Always send one of: `"android"`, `"ios"`, `"web"`.

```dart
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

String currentPlatform() {
  if (kIsWeb) return 'web';
  if (Platform.isAndroid) return 'android';
  if (Platform.isIOS) return 'ios';
  throw UnsupportedError('Unsupported platform');
}
```

---

## 4. API contract

Base URL: `{API_BASE}/api/v1`. All authenticated endpoints take `Authorization: Bearer <sanctum token>`.

### 4.1 `POST /auth/login` — send device fields together with credentials

**Request body:**

```json
{
  "login": "+964771234567",
  "password": "secret123",
  "device_name": "Pixel 8",
  "device_id": "8f3c2b9a-0e9c-4a71-9c2b-...",
  "platform": "android",
  "fcm_token": "<from FirebaseMessaging.instance.getToken()>",
  "app_version": "1.2.3"
}
```

Validation rules:
- `device_id`, `platform`, `fcm_token` may be omitted **as a group**, but if `fcm_token` is sent, then `device_id` and `platform` are required too.
- If the user denies notification permission, omit all three. Register later via `POST /auth/me/devices` once permission is granted.

**Response:** `200` with `{ "data": { "user": {...}, "token": "...", "token_type": "Bearer" } }`.

### 4.2 `POST /auth/me/devices` — register / refresh this device

Call in these cases:
1. App startup if the user is already logged in (detect token refresh since last session).
2. `FirebaseMessaging.instance.onTokenRefresh` fires.
3. User grants notification permission after login.

**Request body:**

```json
{
  "device_id": "8f3c2b9a-...",
  "platform": "android",
  "fcm_token": "<current FCM registration token>",
  "app_version": "1.2.3"
}
```

**Response:** `200` with `{"success": true, "message": "Device registered for push notifications."}`.

The endpoint **upserts by `device_id`**, so calling it repeatedly is safe and idempotent.

### 4.3 `DELETE /auth/me/devices` — unregister without logging out

For a "disable notifications" toggle in app settings.

**Request body:**

```json
{ "device_id": "8f3c2b9a-..." }
```

### 4.4 `POST /auth/logout` — logout and unregister this device

Always send `device_id` in the body so pushes stop for **this** device only (tablet / other phone of the same user remain registered).

**Request body:**

```json
{ "device_id": "8f3c2b9a-..." }
```

---

## 5. Flutter wiring flow

### 5.1 App startup (once, in `main()`)

```dart
await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
await FirebaseMessaging.instance.requestPermission();

FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
  if (authStore.isLoggedIn) {
    await api.registerDevice(newToken); // calls POST /auth/me/devices
  }
});

FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
FirebaseMessaging.onBackgroundMessage(_handleBackgroundMessage);
```

### 5.2 Login call — build the body

```dart
Future<void> login(String login, String password) async {
  final deviceId = await deviceIdService.getOrCreate();
  final fcmToken = await FirebaseMessaging.instance.getToken();
  final platform = currentPlatform();
  final appVersion = (await PackageInfo.fromPlatform()).version;

  final body = {
    'login': login,
    'password': password,
    'device_name': await _deviceLabel(),
    if (fcmToken != null) ...{
      'device_id': deviceId,
      'platform': platform,
      'fcm_token': fcmToken,
      'app_version': appVersion,
    },
  };

  final res = await http.post(Uri.parse('$base/auth/login'), body: jsonEncode(body), headers: _jsonHeaders);
  // store res['data']['token']
}
```

### 5.3 Logout call

```dart
Future<void> logout() async {
  final deviceId = await deviceIdService.getOrCreate();
  await http.post(
    Uri.parse('$base/auth/logout'),
    body: jsonEncode({'device_id': deviceId}),
    headers: _authJsonHeaders,
  );
  await authStore.clear();
}
```

---

## 6. Handling incoming pushes

The backend's `toFcm()` payload returns a shape like:

```json
{
  "title": "New message from Ali",
  "body": "Hi, are you available today?",
  "data": {
    "type": "new_message",
    "conversation_uuid": "abc-123",
    "sender_id": 42
  }
}
```

In Flutter, route the user based on `data.type`:

| `data.type`                   | Action |
|-------------------------------|--------|
| `new_message`                 | Open conversation screen for `data.conversation_uuid` |
| `service_request_received`    | Open service request for `data.service_request_uuid` |
| `service_request_accepted`    | Refresh request list + open detail |
| `professional_arrived`        | Show arrival banner |
| `service_completed`           | Open review screen |

---

## 7. Edge cases — do not skip these

1. **User denies permission** → don't send `fcm_token` at login. When they later enable it in settings, fetch the token and call `POST /auth/me/devices`.
2. **`getToken()` returns null** → skip sending device fields; retry on next app launch.
3. **User A logs out, user B logs in on same device** → `device_id` stays the same, but the backend reassigns `user_id` on `POST /auth/login`. You don't need to do anything special.
4. **Uninstall + reinstall** → new `device_id`. Old row stays until FCM reports the token invalid, then backend purges it. No action from Flutter.
5. **Multiple simultaneous sessions on two devices** → each has its own `device_id`. Both receive pushes. This is the intended behavior.

---

## 8. What changed on the backend (reference)

- **New table:** `device_tokens` — `user_id`, `device_id` (unique), `token`, `platform`, `app_version`, `last_used_at`.
- **Removed:** `users.fcm_token` column.
- **New routes:**
  - `POST /api/v1/auth/me/devices` — register/refresh device
  - `DELETE /api/v1/auth/me/devices` — unregister device
- **Changed routes:**
  - `POST /api/v1/auth/login` — now accepts `device_id`, `platform`, `fcm_token`, `app_version` (all optional, but `device_id`+`platform` are required together with `fcm_token`)
  - `POST /api/v1/auth/logout` — now accepts optional `device_id` to unregister the caller's device
- **Removed route:** `PUT /api/v1/auth/me/fcm-token` (replaced by `POST /auth/me/devices`)

---

## 9. Acceptance checklist for the Flutter agent

- [ ] `DeviceIdService` persists a UUID in secure storage
- [ ] Login request sends `device_id`, `platform`, `fcm_token`, `app_version` when FCM token is available
- [ ] Logout request sends `device_id` in body
- [ ] `onTokenRefresh` triggers `POST /auth/me/devices`
- [ ] A "Notifications" settings toggle calls `DELETE /auth/me/devices` (off) and `POST /auth/me/devices` (on)
- [ ] Foreground and background message handlers route on `data.type`
- [ ] Manual test: push from Firebase Console to the device's FCM token shows the notification
