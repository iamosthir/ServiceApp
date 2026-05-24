import '../auth_repository.dart' show OtpPurpose;

/// Request body for `POST /auth/otp/send`.
class SendOtpRequest {
  final String phone;
  final OtpPurpose purpose;

  const SendOtpRequest({required this.phone, required this.purpose});

  Map<String, dynamic> toJson() => {
        'phone': phone,
        'purpose': purpose.apiValue,
      };
}

/// Request body for `POST /auth/otp/verify`.
class VerifyOtpRequest {
  final String phone;
  final String code;
  final OtpPurpose purpose;

  const VerifyOtpRequest({
    required this.phone,
    required this.code,
    required this.purpose,
  });

  Map<String, dynamic> toJson() => {
        'phone': phone,
        'code': code,
        'purpose': purpose.apiValue,
      };
}
