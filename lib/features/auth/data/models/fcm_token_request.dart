/// Request body for `POST /auth/me/devices` — registers or refreshes
/// the caller's device so push notifications can be delivered to it.
///
/// The endpoint upserts by [deviceId], so calling it repeatedly with
/// the same UUID is safe and idempotent. Trigger it:
///   - on app startup when the user is already logged in,
///   - when `FirebaseMessaging.onTokenRefresh` fires,
///   - when the user grants notification permission after login.
class DeviceRegistrationRequest {
  final String deviceId;
  final String platform;
  final String fcmToken;
  final String? appVersion;

  const DeviceRegistrationRequest({
    required this.deviceId,
    required this.platform,
    required this.fcmToken,
    this.appVersion,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'device_id': deviceId,
        'platform': platform,
        'fcm_token': fcmToken,
        if (appVersion != null && appVersion!.isNotEmpty)
          'app_version': appVersion,
      };
}

/// Request body for `DELETE /auth/me/devices` and `POST /auth/logout` —
/// identifies which device to unregister so pushes stop for this
/// install only, leaving other sessions of the same user untouched.
class DeviceUnregisterRequest {
  final String deviceId;

  const DeviceUnregisterRequest({required this.deviceId});

  Map<String, dynamic> toJson() => <String, dynamic>{'device_id': deviceId};
}
