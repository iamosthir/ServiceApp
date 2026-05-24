/// Request body for `POST /auth/password/forgot`. Only needs the
/// phone number — the backend looks up the account and dispatches a
/// reset OTP through whatever channel is configured server-side.
class ForgotPasswordRequest {
  final String phone;

  const ForgotPasswordRequest({required this.phone});

  Map<String, dynamic> toJson() => {'phone': phone};
}

/// Request body for `POST /auth/password/reset`. Submitted after a
/// successful OTP verify (the reset flow uses the OTP code directly
/// rather than a two-step verify-then-reset handshake).
class ResetPasswordRequest {
  final String phone;
  final String code;
  final String password;
  final String passwordConfirmation;

  const ResetPasswordRequest({
    required this.phone,
    required this.code,
    required this.password,
    required this.passwordConfirmation,
  });

  Map<String, dynamic> toJson() => {
        'phone': phone,
        'code': code,
        'password': password,
        'password_confirmation': passwordConfirmation,
      };
}
