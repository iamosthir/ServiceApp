import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/providers/app_settings_provider.dart';
import '../../../core/services/device_id_service.dart';
import '../data/auth_repository.dart';
import '../data/auth_response.dart';
import '../data/models/fcm_token_request.dart';
import '../data/models/login_request.dart';
import '../data/models/otp_request.dart';
import '../data/models/password_request.dart';
import '../data/models/register_request.dart';
import 'fcm_token_provider.dart';

/// Outcome of a successful `signInWithEmail` call, used by the login
/// screen to decide whether to land the user on home or bounce them
/// to the OTP screen for phone verification.
enum LoginOutcome {
  home,
  phoneVerificationRequired,
}

/// Controller that the auth screens drive. The public method signatures
/// match what the existing screens already call — no UI changes needed.
///
/// Multi-step flows (phone-OTP login, registration, password reset) need
/// to remember context across screen pushes (`phone`, `purpose`, and the
/// verified `code` for the reset flow). Those are held as instance fields
/// on the notifier rather than in [AuthState] because they're internal
/// to the in-progress flow and not consumed by the rest of the app.
class AuthController extends AsyncNotifier<void> {
  String? _pendingPhone;
  OtpPurpose? _pendingPurpose;
  String? _pendingResetCode;

  AuthRepository get _repo => ref.read(authRepositoryProvider);
  AuthStateNotifier get _authState => ref.read(authStateProvider.notifier);
  FcmTokenReader get _fcmReader => ref.read(fcmTokenReaderProvider);
  DeviceIdService get _deviceIds => ref.read(deviceIdServiceProvider);
  String get _currentLocale =>
      ref.read(appSettingsProvider).locale.languageCode;

  /// Exposed so the OTP screen can hydrate from the `phone` query
  /// parameter when the user deep-links or restarts the app mid-flow.
  String? get pendingPhone => _pendingPhone;
  OtpPurpose? get pendingPurpose => _pendingPurpose;

  @override
  Future<void> build() async {}

  // ── Sign-in ────────────────────────────────────────────────────────

  /// Phone-only login flow: sends an OTP for the `login` purpose. The
  /// backend's OTP verify step does NOT issue a token (it only echoes
  /// `verified: true`), so this flow ends with a verified phone but no
  /// session — full sign-in still requires a password via [signInWithEmail].
  Future<void> signInWithPhone(String phone) async {
    state = const AsyncLoading();
    final result = await _repo.sendOtp(
      SendOtpRequest(phone: phone, purpose: OtpPurpose.login),
    );
    state = result.when(
      success: (_) {
        _pendingPhone = phone;
        _pendingPurpose = OtpPurpose.login;
        return const AsyncData(null);
      },
      failure: (e) => AsyncError(e, StackTrace.current),
    );
  }

  /// Direct sign-in with a phone or email and password. Returns a
  /// [LoginOutcome] so the screen knows whether to land on `/home`
  /// or detour through OTP for phone verification. On failure, the
  /// provider state is set to [AsyncError] and the method returns
  /// `null`; callers inspect `state.hasError` + `state.error` to
  /// render inline messages.
  Future<LoginOutcome?> signInWithEmail(
    String emailOrPhone,
    String password,
  ) async {
    state = const AsyncLoading();
    final fcmToken = await _fcmReader.getToken();
    final deviceId = await _deviceIds.getOrCreate();
    final deviceLabel = await readDeviceLabel();
    final appVersion = await readAppVersion();
    debugPrint('[auth] login payload: device_id=$deviceId '
        'platform=${currentPlatformName()} '
        'fcm_token=${fcmToken == null ? 'null' : 'present(${fcmToken.length})'} '
        'app_version=$appVersion');
    final result = await _repo.login(
      LoginRequest(
        login: emailOrPhone,
        password: password,
        deviceName: deviceLabel,
        deviceId: deviceId,
        platform: currentPlatformName(),
        fcmToken: fcmToken,
        appVersion: appVersion,
      ),
    );

    return result.when(
      success: (response) {
        return _onSessionStarted(response);
      },
      failure: (e) {
        state = AsyncError<void>(e, StackTrace.current);
        return null;
      },
    );
  }

  // ── Registration ───────────────────────────────────────────────────

  /// Creates an account and starts a session in one round-trip. The
  /// backend dispatches an OTP automatically (`otp_sent: true`), so the
  /// caller can navigate straight to the OTP screen for phone verification.
  ///
  /// `governorate_id` is hardcoded to 1 for now — the existing register
  /// screen does not collect it. Add a governorate selector to the screen
  /// when this becomes a real signup requirement.
  Future<void> register({
    required String fullName,
    required String phone,
    String? email,
    required String password,
  }) async {
    state = const AsyncLoading();
    final result = await _repo.register(
      RegisterRequest(
        fullName: fullName,
        phone: phone,
        email: email,
        password: password,
        passwordConfirmation: password,
        locale: _currentLocale,
        governorateId: 1,
      ),
    );
    state = await result.when(
      success: (response) async {
        await _authState.startSession(
          token: response.token,
          user: response.user,
        );
        _pendingPhone = phone;
        _pendingPurpose = OtpPurpose.registration;
        // Register already carries a fresh token, so the FCM update
        // can run authenticated. Fire-and-forget — a push-binding
        // failure should never block the happy path.
        await _pushFcmTokenIfAvailable();
        return const AsyncData<void>(null);
      },
      failure: (e) async => AsyncError<void>(e, StackTrace.current),
    );
  }

  // ── OTP ────────────────────────────────────────────────────────────

  /// Lets the OTP screen seed the in-flight flow from its widget
  /// parameters when no controller state is in memory — e.g. after a
  /// deep link or a hot restart. Idempotent: if the controller already
  /// has a pending phone for the same purpose, this is a no-op.
  void adoptPending({required String phone, required OtpPurpose purpose}) {
    if (_pendingPhone == phone && _pendingPurpose == purpose) return;
    _pendingPhone = phone;
    _pendingPurpose = purpose;
    _pendingResetCode = null;
  }

  /// Verifies the OTP for whichever flow is currently in flight. Uses
  /// the phone + purpose stored by [signInWithPhone], [register], or
  /// [requestPasswordReset].
  ///
  /// Returns `true` if the code was accepted, `false` otherwise. For the
  /// password-reset purpose, the verified code is cached so [resetPassword]
  /// can submit it without the screen needing to pass it explicitly.
  Future<bool> verifyOtp(String code) async {
    final phone = _pendingPhone;
    final purpose = _pendingPurpose;
    if (phone == null || purpose == null) {
      state = AsyncError(
        const ServerException(
          message: 'No OTP request is in progress. Start the flow again.',
        ),
        StackTrace.current,
      );
      return false;
    }

    state = const AsyncLoading();
    final result = await _repo.verifyOtp(
      VerifyOtpRequest(phone: phone, code: code, purpose: purpose),
    );

    return result.when(
      success: (verified) {
        state = const AsyncData(null);
        if (verified && purpose == OtpPurpose.passwordReset) {
          _pendingResetCode = code;
        }
        if (verified &&
            (purpose == OtpPurpose.registration ||
                purpose == OtpPurpose.phoneVerify)) {
          final cached = ref.read(authStateProvider).currentUser;
          if (cached != null) {
            _authState.setUser(cached.copyWith(phoneVerified: true));
          }
        }
        return verified;
      },
      failure: (e) {
        state = AsyncError(e, StackTrace.current);
        return false;
      },
    );
  }

  /// Re-dispatches the OTP for the in-flight flow.
  Future<void> resendOtp() async {
    final phone = _pendingPhone;
    final purpose = _pendingPurpose;
    if (phone == null || purpose == null) return;

    state = const AsyncLoading();
    final result = await _repo.sendOtp(
      SendOtpRequest(phone: phone, purpose: purpose),
    );
    state = result.when(
      success: (_) => const AsyncData(null),
      failure: (e) => AsyncError(e, StackTrace.current),
    );
  }

  // ── Password recovery ──────────────────────────────────────────────

  /// Kicks off the password-reset flow by asking the backend to send a
  /// reset code to [phone]. Stores the phone + purpose so [verifyOtp] and
  /// [resetPassword] can reuse them.
  Future<void> requestPasswordReset(String phone) async {
    state = const AsyncLoading();
    final result = await _repo.forgotPassword(
      ForgotPasswordRequest(phone: phone),
    );
    state = result.when(
      success: (_) {
        _pendingPhone = phone;
        _pendingPurpose = OtpPurpose.passwordReset;
        _pendingResetCode = null;
        return const AsyncData(null);
      },
      failure: (e) => AsyncError(e, StackTrace.current),
    );
  }

  /// Completes the reset using the phone + verified code held internally.
  /// Call this *after* [verifyOtp] has succeeded with the
  /// `passwordReset` purpose.
  Future<void> resetPassword(String password) async {
    final phone = _pendingPhone;
    final code = _pendingResetCode;
    if (phone == null || code == null) {
      state = AsyncError(
        const ServerException(
          message:
              'Verify the reset code before submitting a new password.',
        ),
        StackTrace.current,
      );
      return;
    }

    state = const AsyncLoading();
    final result = await _repo.resetPassword(
      ResetPasswordRequest(
        phone: phone,
        code: code,
        password: password,
        passwordConfirmation: password,
      ),
    );
    state = result.when(
      success: (_) {
        _clearPending();
        return const AsyncData(null);
      },
      failure: (e) => AsyncError(e, StackTrace.current),
    );
  }

  // ── Session lifecycle ──────────────────────────────────────────────

  /// Logs out server-side then clears local secure storage. Sends the
  /// `device_id` so the backend only removes this install's FCM row —
  /// the user's other active devices keep receiving pushes.
  ///
  /// Failures on the server call are intentionally swallowed: the local
  /// session is still wiped so a stale token can't survive a network blip.
  Future<void> logout() async {
    state = const AsyncLoading();
    final deviceId = await _deviceIds.getOrCreate();
    await _repo.logout(deviceId: deviceId);
    await _authState.clear();
    _clearPending();
    state = const AsyncData(null);
  }

  /// Refreshes the cached user from `GET /auth/me`. Called by the splash
  /// screen on app start when a token is already in secure storage.
  /// Returns true when a fresh user was fetched; false when the server
  /// rejected the token (the 401 interceptor will have cleared state
  /// already, so the splash screen just routes to login).
  Future<bool> loadCurrentUser() async {
    final result = await _repo.getProfile();
    return result.when(
      success: (user) {
        _authState.setUser(user);
        // Sync theme and locale from the server on app startup.
        _syncSettingsFromUser(user);
        return true;
      },
      failure: (_) => false,
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────

  Future<LoginOutcome> _onSessionStarted(AuthResponse response) async {
    await _authState.startSession(
      token: response.token,
      user: response.user,
    );
    _clearPending();

    // Sync theme and locale from the server (source of truth).
    _syncSettingsFromUser(response.user);

    // Bind the current FCM token to this fresh session. Never block the
    // login flow on failure — push delivery is a best-effort extra.
    await _pushFcmTokenIfAvailable();

    state = const AsyncData<void>(null);

    if (!response.user.phoneVerified) {
      // Backend issued a token but still flagged the phone as unverified.
      // The screen will detour through OTP before unlocking home.
      _pendingPhone = response.user.phone;
      _pendingPurpose = OtpPurpose.phoneVerify;
      return LoginOutcome.phoneVerificationRequired;
    }
    return LoginOutcome.home;
  }

  /// Syncs the user's theme and locale preferences from the server
  /// response into the local [AppSettingsNotifier]. The server is the
  /// source of truth — on login and on every `loadCurrentUser` (splash),
  /// we overwrite local prefs with whatever the server has.
  void _syncSettingsFromUser(AuthUser user) {
    final settingsNotifier = ref.read(appSettingsProvider.notifier);
    if (user.locale != null && user.locale!.isNotEmpty) {
      settingsNotifier.setLocale(Locale(user.locale!));
    }
    if (user.theme != null && user.theme!.isNotEmpty) {
      settingsNotifier.setThemeMode(
        user.theme == 'dark' ? ThemeMode.dark : ThemeMode.light,
      );
    }
  }

  /// Registers (or refreshes) this device with the backend so pushes
  /// can reach it. Safe to call repeatedly — the backend upserts by
  /// `device_id`. Used both after login/register and from the settings
  /// "notifications" toggle.
  ///
  /// Runs unconditionally on session start (even when the login call
  /// already carried the token) because:
  ///   a) it's idempotent, and
  ///   b) on cold starts where `getToken()` was null during login, the
  ///      token often becomes available a couple of seconds later — the
  ///      retry inside [FirebaseFcmTokenReader] picks it up here.
  Future<void> _pushFcmTokenIfAvailable() async {
    final token = await _fcmReader.getToken();
    if (token == null || token.isEmpty) {
      debugPrint('[auth] device registration skipped — no FCM token');
      return;
    }
    final deviceId = await _deviceIds.getOrCreate();
    final appVersion = await readAppVersion();
    final result = await _repo.registerDevice(DeviceRegistrationRequest(
      deviceId: deviceId,
      platform: currentPlatformName(),
      fcmToken: token,
      appVersion: appVersion,
    ));
    result.when(
      success: (_) => debugPrint('[auth] device registered ok ($deviceId)'),
      failure: (e) => debugPrint('[auth] device registration failed: $e'),
    );
  }

  /// Public entry point for:
  ///   - `FirebaseMessaging.onTokenRefresh` → re-register with the new token.
  ///   - App startup when an existing session is detected → refresh binding.
  ///   - Settings toggle flipped from off → on.
  Future<void> registerDeviceIfLoggedIn() async {
    if (!ref.read(authStateProvider).isAuthenticated) return;
    await _pushFcmTokenIfAvailable();
  }

  /// Public entry point for the settings "notifications" toggle flipped
  /// from on → off. Removes just this install, leaving the session
  /// intact (the user stays logged in).
  Future<void> unregisterDeviceFromPushes() async {
    if (!ref.read(authStateProvider).isAuthenticated) return;
    final deviceId = await _deviceIds.getOrCreate();
    await _repo.unregisterDevice(DeviceUnregisterRequest(deviceId: deviceId));
  }

  void _clearPending() {
    _pendingPhone = null;
    _pendingPurpose = null;
    _pendingResetCode = null;
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(AuthController.new);
