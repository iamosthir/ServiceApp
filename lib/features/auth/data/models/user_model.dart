/// Public entry point for the signed-in user model.
///
/// The actual [AuthUser] class lives in `core/auth/auth_state.dart`
/// because it is owned by the global [AuthState] and is imported by
/// the api client wiring as well as the auth feature. This file just
/// re-exports it so feature code can import the user from the
/// conventional `features/auth/data/models/` path alongside the
/// request DTOs.
library;

export '../../../../core/auth/auth_state.dart' show AuthUser;
