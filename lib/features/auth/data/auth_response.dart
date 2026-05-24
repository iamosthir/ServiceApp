import '../../../core/auth/auth_state.dart';

/// Wraps the `data` payload returned by the auth endpoints that issue a
/// session — `POST /auth/login` and `POST /auth/register` — both of
/// which respond with `{ user, token, token_type, otp_sent? }`.
class AuthResponse {
  final AuthUser user;
  final String token;
  final String tokenType;

  /// Only present on register — the backend sets it to `true` when an
  /// OTP was dispatched as part of account creation. Useful for the
  /// register screen to skip the manual "send OTP" step before showing
  /// the OTP screen.
  final bool otpSent;

  const AuthResponse({
    required this.user,
    required this.token,
    this.tokenType = 'Bearer',
    this.otpSent = false,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'];
    return AuthResponse(
      user: userJson is Map<String, dynamic>
          ? AuthUser.fromJson(userJson)
          : const AuthUser(id: ''),
      token: json['token'] as String? ?? '',
      tokenType: json['token_type'] as String? ?? 'Bearer',
      otpSent: json['otp_sent'] as bool? ?? false,
    );
  }
}

/// Response from `POST /auth/otp/send` and `POST /auth/password/forgot`.
/// Both return `{ phone, expires_at, ... }` with no token.
class OtpSendResponse {
  final String phone;
  final String? purpose;
  final DateTime? expiresAt;

  const OtpSendResponse({
    required this.phone,
    this.purpose,
    this.expiresAt,
  });

  factory OtpSendResponse.fromJson(Map<String, dynamic> json) {
    return OtpSendResponse(
      phone: json['phone'] as String? ?? '',
      purpose: json['purpose'] as String?,
      expiresAt: json['expires_at'] is String
          ? DateTime.tryParse(json['expires_at'] as String)
          : null,
    );
  }
}
