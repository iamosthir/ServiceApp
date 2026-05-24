/// Request body for `POST /auth/register`.
///
/// `email` is optional on the client — omitting it tells the backend
/// this is a phone-first signup. `locale` and `governorate_id` are
/// required by the backend (they seed the new profile) so the caller
/// must supply them.
class RegisterRequest {
  final String fullName;
  final String phone;
  final String? email;
  final String password;
  final String passwordConfirmation;
  final String locale;
  final int governorateId;

  const RegisterRequest({
    required this.fullName,
    required this.phone,
    this.email,
    required this.password,
    required this.passwordConfirmation,
    required this.locale,
    required this.governorateId,
  });

  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName,
      'phone': phone,
      if (email != null && email!.isNotEmpty) 'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
      'locale': locale,
      'governorate_id': governorateId,
    };
  }
}
