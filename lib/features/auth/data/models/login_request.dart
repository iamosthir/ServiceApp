/// Request body for `POST /auth/login`.
///
/// [login] accepts either a phone number or an email — the backend
/// resolves which field to use. [deviceName] is required by Sanctum
/// to label the issued token.
///
/// The `(deviceId, platform, fcmToken)` trio is optional **as a group**:
/// when `fcmToken` is present the other two are required, and when it's
/// absent all three are omitted from the body. The backend enforces
/// this — never send `fcm_token` without `device_id` + `platform`.
class LoginRequest {
  final String login;
  final String password;
  final String deviceName;
  final String? deviceId;
  final String? platform;
  final String? fcmToken;
  final String? appVersion;

  const LoginRequest({
    required this.login,
    required this.password,
    required this.deviceName,
    this.deviceId,
    this.platform,
    this.fcmToken,
    this.appVersion,
  });

  Map<String, dynamic> toJson() {
    final body = <String, dynamic>{
      'login': login,
      'password': password,
      'device_name': deviceName,
    };
    // Contract: fcm_token requires device_id + platform. Ship them as a
    // trio or not at all, so a caller can't accidentally send a token
    // without the device identifiers it must be bound to.
    final token = fcmToken;
    final id = deviceId;
    final plat = platform;
    if (token != null &&
        token.isNotEmpty &&
        id != null &&
        id.isNotEmpty &&
        plat != null &&
        plat.isNotEmpty) {
      body['device_id'] = id;
      body['platform'] = plat;
      body['fcm_token'] = token;
      if (appVersion != null && appVersion!.isNotEmpty) {
        body['app_version'] = appVersion;
      }
    }
    return body;
  }
}
