import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/providers/app_settings_provider.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/providers/auth_provider.dart';

/// Controller for settings-screen actions that hit the API.
///
/// Theme and locale changes are written to the server first; if the
/// server call succeeds the local [AppSettingsNotifier] is also updated
/// so the UI rebuilds immediately. This keeps the server as the source
/// of truth while still giving instant visual feedback.
class SettingsController extends AsyncNotifier<void> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);
  AuthStateNotifier get _authState => ref.read(authStateProvider.notifier);
  AppSettingsNotifier get _settings => ref.read(appSettingsProvider.notifier);

  @override
  Future<void> build() async {}

  // ── Theme ───────────────────────────────────────────────────────────

  /// Toggles theme between light↔dark, syncing to the server.
  Future<void> toggleTheme() async {
    final current = ref.read(appSettingsProvider);
    final newTheme = current.isDark ? 'light' : 'dark';

    state = const AsyncLoading();
    final result = await _repo.updateProfile(theme: newTheme);
    state = result.when(
      success: (user) {
        _authState.setUser(user);
        _settings.setThemeMode(
          newTheme == 'dark' ? ThemeMode.dark : ThemeMode.light,
        );
        return const AsyncData(null);
      },
      failure: (e) => AsyncError(e, StackTrace.current),
    );
  }

  // ── Locale ──────────────────────────────────────────────────────────

  /// Sets locale to the given language code, syncing to the server.
  Future<void> setLocale(String langCode) async {
    state = const AsyncLoading();
    final result = await _repo.updateProfile(locale: langCode);
    state = result.when(
      success: (user) {
        _authState.setUser(user);
        _settings.setLocale(Locale(langCode));
        return const AsyncData(null);
      },
      failure: (e) => AsyncError(e, StackTrace.current),
    );
  }

  // ── Password ────────────────────────────────────────────────────────

  /// Changes the user's password.
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    state = const AsyncLoading();
    final result = await _repo.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    return result.when(
      success: (_) {
        state = const AsyncData(null);
        return true;
      },
      failure: (e) {
        state = AsyncError(e, StackTrace.current);
        return false;
      },
    );
  }

  // ── Avatar ──────────────────────────────────────────────────────────

  /// Uploads a new avatar image.
  Future<bool> uploadAvatar(String filePath) async {
    state = const AsyncLoading();
    final result = await _repo.uploadAvatar(filePath);
    return result.when(
      success: (user) {
        _authState.setUser(user);
        state = const AsyncData(null);
        return true;
      },
      failure: (e) {
        state = AsyncError(e, StackTrace.current);
        return false;
      },
    );
  }

  // ── Profile update ──────────────────────────────────────────────────

  /// Updates profile fields (name, email, governorate).
  Future<bool> updateProfile({
    String? fullName,
    String? email,
    int? governorateId,
  }) async {
    state = const AsyncLoading();
    final result = await _repo.updateProfile(
      fullName: fullName,
      email: email,
      governorateId: governorateId,
    );
    return result.when(
      success: (user) {
        _authState.setUser(user);
        state = const AsyncData(null);
        return true;
      },
      failure: (e) {
        state = AsyncError(e, StackTrace.current);
        return false;
      },
    );
  }

  // ── Logout ──────────────────────────────────────────────────────────

  /// Server-side logout + local cleanup. Delegates to [AuthController].
  Future<void> logout() async {
    await ref.read(authControllerProvider.notifier).logout();
  }
}

final settingsControllerProvider =
    AsyncNotifierProvider<SettingsController, void>(SettingsController.new);

/// Convenience helper: extracts the error message from the provider state.
String? settingsErrorMessage(AsyncValue<void> state) {
  if (!state.hasError) return null;
  final error = state.error;
  if (error is AppException) return error.message;
  return error?.toString();
}
