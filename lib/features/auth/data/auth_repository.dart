import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/base_repository.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/models/api_response.dart';
import 'auth_response.dart';
import 'models/fcm_token_request.dart';
import 'models/login_request.dart';
import 'models/otp_request.dart';
import 'models/password_request.dart';
import 'models/register_request.dart';

/// Purpose tags accepted by `POST /auth/otp/send` and `POST /auth/otp/verify`.
/// Kept as a typed enum so the controller can't accidentally pass an
/// unknown value (the backend rejects unknown purposes with a 422).
enum OtpPurpose {
  registration,
  login,
  passwordReset,
  phoneVerify;

  String get apiValue => switch (this) {
        OtpPurpose.registration => 'registration',
        OtpPurpose.login => 'login',
        OtpPurpose.passwordReset => 'password_reset',
        OtpPurpose.phoneVerify => 'phone_verify',
      };

  static OtpPurpose? tryParse(String? value) {
    return switch (value) {
      'registration' => OtpPurpose.registration,
      'login' => OtpPurpose.login,
      'password_reset' => OtpPurpose.passwordReset,
      'phone_verify' => OtpPurpose.phoneVerify,
      _ => null,
    };
  }
}

/// Repository for the `Auth` and `Me (Profile)` folders of the
/// "Hirfli API v1" Postman collection. Every method returns a
/// [Result] from `core/models/api_response.dart` — repositories never
/// throw to the controller layer.
class AuthRepository extends BaseRepository {
  AuthRepository(super.dio);

  // Reused per-call options for unauthenticated endpoints. `skipUnauthorized`
  // tells the global UnauthorizedInterceptor not to clear the session
  // when this specific call returns 401 — a wrong-password response is
  // a per-call business error, not a session-expired event. The 401 +
  // logout pipeline is reserved for accidentally-expired tokens on
  // already-authenticated requests.
  static final Options _publicAuthOptions = Options(
    extra: const {'skipUnauthorized': true},
  );

  // ── Account creation & sign-in ─────────────────────────────────────

  /// `POST /auth/register`
  ///
  /// Backend also dispatches an OTP automatically (response includes
  /// `otp_sent: true`) so the UI can jump straight to the OTP screen
  /// after this call without an extra `sendOtp` round-trip.
  Future<Result<AuthResponse>> register(RegisterRequest request) {
    return post<AuthResponse>(
      ApiEndpoints.auth.register,
      data: request.toJson(),
      options: _publicAuthOptions,
      mapper: (json) => AuthResponse.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `POST /auth/login`
  ///
  /// The `login` field on [LoginRequest] accepts either a phone number
  /// or an email address — the backend resolves which one.
  Future<Result<AuthResponse>> login(LoginRequest request) {
    return post<AuthResponse>(
      ApiEndpoints.auth.login,
      data: request.toJson(),
      options: _publicAuthOptions,
      mapper: (json) => AuthResponse.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `POST /auth/logout` — revokes the current Sanctum token.
  ///
  /// Sends [deviceId] in the body (per the push-integration contract) so
  /// only this install's FCM subscription is removed — the same user's
  /// other active devices keep receiving pushes.
  Future<Result<void>> logout({String? deviceId}) {
    return post<void>(
      ApiEndpoints.auth.logout,
      data: (deviceId != null && deviceId.isNotEmpty)
          ? {'device_id': deviceId}
          : null,
      mapper: (_) {},
    );
  }

  // ── OTP ────────────────────────────────────────────────────────────

  /// `POST /auth/otp/send`
  Future<Result<OtpSendResponse>> sendOtp(SendOtpRequest request) {
    return post<OtpSendResponse>(
      ApiEndpoints.auth.sendOtp,
      data: request.toJson(),
      options: _publicAuthOptions,
      mapper: (json) => OtpSendResponse.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `POST /auth/otp/verify` — returns true on success. The backend
  /// only echoes `{ verified: true }` here; no token is issued, so the
  /// caller is responsible for the next step (e.g. enabling password
  /// reset, marking the phone as verified locally, etc.).
  Future<Result<bool>> verifyOtp(VerifyOtpRequest request) {
    return post<bool>(
      ApiEndpoints.auth.verifyOtp,
      data: request.toJson(),
      options: _publicAuthOptions,
      mapper: (json) {
        if (json is Map<String, dynamic>) {
          return json['verified'] as bool? ?? true;
        }
        return true;
      },
    );
  }

  // ── Password recovery ──────────────────────────────────────────────

  /// `POST /auth/password/forgot` — sends a reset OTP to the phone.
  Future<Result<OtpSendResponse>> forgotPassword(
    ForgotPasswordRequest request,
  ) {
    return post<OtpSendResponse>(
      ApiEndpoints.auth.forgotPassword,
      data: request.toJson(),
      options: _publicAuthOptions,
      mapper: (json) => OtpSendResponse.fromJson(
        json is Map<String, dynamic>
            ? json
            : <String, dynamic>{'phone': request.phone},
      ),
    );
  }

  /// `POST /auth/password/reset` — completes the forgot-password flow.
  Future<Result<void>> resetPassword(ResetPasswordRequest request) {
    return post<void>(
      ApiEndpoints.auth.resetPassword,
      data: request.toJson(),
      options: _publicAuthOptions,
      mapper: (_) {},
    );
  }

  // ── Authenticated profile ──────────────────────────────────────────

  /// `GET /auth/me` — fetches the currently signed-in user. Used by the
  /// splash screen to rehydrate the cached user before deciding routes.
  Future<Result<AuthUser>> getProfile() {
    return get<AuthUser>(
      ApiEndpoints.auth.me,
      mapper: (json) => AuthUser.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `PUT /auth/me` — updates profile fields. All fields are optional;
  /// the backend merges only those present in the request body.
  ///
  /// Body: `{ full_name, email, locale, theme, governorate_id }`
  /// Returns the updated [AuthUser].
  Future<Result<AuthUser>> updateProfile({
    String? fullName,
    String? email,
    String? locale,
    String? theme,
    int? governorateId,
  }) {
    final data = <String, dynamic>{
      if (fullName != null) 'full_name': fullName,
      if (email != null) 'email': email,
      if (locale != null) 'locale': locale,
      if (theme != null) 'theme': theme,
      if (governorateId != null) 'governorate_id': governorateId,
    };
    return put<AuthUser>(
      ApiEndpoints.auth.updateMe,
      data: data,
      mapper: (json) => AuthUser.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `POST /auth/me/avatar` — uploads a new avatar image (multipart).
  /// The response includes the updated user with the new `avatar_url`.
  Future<Result<AuthUser>> uploadAvatar(String filePath) {
    return upload<AuthUser>(
      ApiEndpoints.auth.avatar,
      files: {'avatar': filePath},
      mapper: (json) {
        // Response: { user: {...}, paths: {...} } — we only need the user.
        if (json is Map<String, dynamic> && json.containsKey('user')) {
          return AuthUser.fromJson(json['user'] as Map<String, dynamic>);
        }
        return AuthUser.fromJson(json as Map<String, dynamic>);
      },
    );
  }

  /// `PUT /auth/me/password` — changes the authenticated user's password.
  ///
  /// Body: `{ current_password, password, password_confirmation }`
  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return put<void>(
      ApiEndpoints.auth.changePassword,
      data: {
        'current_password': currentPassword,
        'password': newPassword,
        'password_confirmation': newPassword,
      },
      mapper: (_) {},
    );
  }

  /// `POST /auth/me/devices` — registers or refreshes this device's FCM
  /// token so the backend can route pushes to it. The endpoint upserts
  /// by `device_id`, so calling it repeatedly is safe and idempotent.
  ///
  /// Called on:
  ///   - app startup when the user is already logged in,
  ///   - `FirebaseMessaging.onTokenRefresh`,
  ///   - the user toggling notifications back on in settings,
  ///   - successful login / register when a token is already available.
  Future<Result<void>> registerDevice(DeviceRegistrationRequest request) {
    return post<void>(
      ApiEndpoints.auth.devices,
      data: request.toJson(),
      mapper: (_) {},
    );
  }

  /// `DELETE /auth/me/devices` — unregisters this device without
  /// ending the session. Used by the "disable notifications" toggle.
  Future<Result<void>> unregisterDevice(DeviceUnregisterRequest request) {
    return delete<void>(
      ApiEndpoints.auth.devices,
      data: request.toJson(),
      mapper: (_) {},
    );
  }

  /// `PUT /auth/me/location` — syncs the device's current coordinates
  /// with the backend so the home feed and nearby-professionals queries
  /// are centered on where the user actually is. [governorateId] is
  /// optional; when null the backend infers it from the lat/lng.
  ///
  /// Returns the updated [AuthUser] so the auth state notifier can
  /// refresh its cached user with the new `latitude` / `longitude` /
  /// `governorate_id` values without a separate `GET /auth/me` round trip.
  Future<Result<AuthUser>> updateLocation({
    required double latitude,
    required double longitude,
    int? governorateId,
  }) {
    return put<AuthUser>(
      ApiEndpoints.auth.updateLocation,
      data: {
        'latitude': latitude,
        'longitude': longitude,
        'governorate_id': ?governorateId,
      },
      mapper: (json) => AuthUser.fromJson(json as Map<String, dynamic>),
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return AuthRepository(dio);
});
