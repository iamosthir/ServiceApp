import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'token_storage.dart';

/// User model that mirrors the `data.user` payload returned by the
/// Hirfli auth endpoints (register / login / me). Every field is
/// optional except [id] because Laravel resources occasionally omit
/// columns when they're null on the row, and the same model is used
/// for partial updates (e.g. PUT /auth/me).
///
/// Keep [raw] populated so feature code can opportunistically read
/// fields we haven't promoted yet without forcing a model migration.
class AuthUser {
  final String id;
  final String? uuid;
  final String? fullName;
  final String? email;
  final bool emailVerified;
  final String? phone;
  final bool phoneVerified;
  final String? avatarUrl;
  final String? role;
  final String? locale;
  final String? theme;
  final double? latitude;
  final double? longitude;
  final int? governorateId;
  final String? approvalStatus;
  final bool isOnline;
  final DateTime? lastSeenAt;
  final DateTime? createdAt;
  final Map<String, dynamic> raw;

  const AuthUser({
    required this.id,
    this.uuid,
    this.fullName,
    this.email,
    this.emailVerified = false,
    this.phone,
    this.phoneVerified = false,
    this.avatarUrl,
    this.role,
    this.locale,
    this.theme,
    this.latitude,
    this.longitude,
    this.governorateId,
    this.approvalStatus,
    this.isOnline = false,
    this.lastSeenAt,
    this.createdAt,
    this.raw = const {},
  });

  bool get isProfessional => role == 'professional';
  bool get isCustomer => role == 'customer';
  bool get isPending => approvalStatus == 'pending';
  bool get isApproved => approvalStatus == 'approved';

  /// Backend user IDs are integers. We carry them as strings (the
  /// canonical [id] field), but features that need to compare against
  /// a `sender_id` / `recipient_id` from a JSON payload need the int.
  int? get idAsInt => int.tryParse(id);

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id']?.toString() ?? '',
      uuid: json['uuid'] as String?,
      fullName: json['full_name'] as String? ?? json['name'] as String?,
      email: json['email'] as String?,
      emailVerified: json['email_verified'] as bool? ?? false,
      phone: json['phone'] as String?,
      phoneVerified: json['phone_verified'] as bool? ?? false,
      avatarUrl: json['avatar_url'] as String? ?? json['avatar'] as String?,
      role: json['role'] as String?,
      locale: json['locale'] as String?,
      theme: json['theme'] as String?,
      latitude: _asDouble(json['latitude']),
      longitude: _asDouble(json['longitude']),
      governorateId: _asInt(json['governorate_id']),
      approvalStatus: (json['professional_profile']
              as Map<String, dynamic>?)?['approval_status'] as String?,
      isOnline: json['is_online'] as bool? ?? false,
      lastSeenAt: _asDate(json['last_seen_at']),
      createdAt: _asDate(json['created_at']),
      raw: json,
    );
  }

  AuthUser copyWith({
    String? id,
    String? uuid,
    String? fullName,
    String? email,
    bool? emailVerified,
    String? phone,
    bool? phoneVerified,
    String? avatarUrl,
    String? role,
    String? locale,
    String? theme,
    double? latitude,
    double? longitude,
    int? governorateId,
    String? approvalStatus,
    bool? isOnline,
    DateTime? lastSeenAt,
    DateTime? createdAt,
    Map<String, dynamic>? raw,
  }) {
    return AuthUser(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      emailVerified: emailVerified ?? this.emailVerified,
      phone: phone ?? this.phone,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      locale: locale ?? this.locale,
      theme: theme ?? this.theme,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      governorateId: governorateId ?? this.governorateId,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      isOnline: isOnline ?? this.isOnline,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      createdAt: createdAt ?? this.createdAt,
      raw: raw ?? this.raw,
    );
  }
}

double? _asDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

DateTime? _asDate(dynamic value) {
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  if (value is DateTime) return value;
  return null;
}

/// Snapshot of the auth subsystem. [hydrated] flips to true after the
/// notifier finishes reading secure storage on app start, so the splash
/// screen can wait for it before deciding where to route.
class AuthState {
  final String? token;
  final AuthUser? currentUser;
  final bool hydrated;

  const AuthState({
    this.token,
    this.currentUser,
    this.hydrated = false,
  });

  bool get isAuthenticated => token != null && token!.isNotEmpty;

  AuthState copyWith({
    String? token,
    AuthUser? currentUser,
    bool? hydrated,
    bool clearToken = false,
    bool clearUser = false,
  }) {
    return AuthState(
      token: clearToken ? null : (token ?? this.token),
      currentUser: clearUser ? null : (currentUser ?? this.currentUser),
      hydrated: hydrated ?? this.hydrated,
    );
  }

  static const AuthState initial = AuthState();
}

class AuthStateNotifier extends StateNotifier<AuthState> {
  AuthStateNotifier(this._storage) : super(AuthState.initial) {
    _hydrate();
  }

  final TokenStorage _storage;

  Future<void> _hydrate() async {
    final token = await _storage.readToken();
    state = state.copyWith(
      token: token,
      hydrated: true,
    );
  }

  /// Persist a new token (e.g. after login / register / OTP verify).
  Future<void> setToken(String token) async {
    await _storage.writeToken(token);
    state = state.copyWith(token: token);
  }

  /// Update the cached user without changing the token.
  void setUser(AuthUser user) {
    state = state.copyWith(currentUser: user);
  }

  /// Convenience for login / register success — persists the token to
  /// secure storage and updates both fields in a single state push.
  Future<void> startSession({
    required String token,
    required AuthUser user,
  }) async {
    await _storage.writeToken(token);
    if (user.id.isNotEmpty) {
      await _storage.writeUserId(user.id);
    }
    state = state.copyWith(token: token, currentUser: user);
  }

  /// Wipe everything — called on logout, on a 401 from any request,
  /// and from the Dio error interceptor.
  Future<void> clear() async {
    await _storage.clear();
    state = state.copyWith(
      hydrated: true,
      clearToken: true,
      clearUser: true,
    );
  }
}

final authStateProvider =
    StateNotifierProvider<AuthStateNotifier, AuthState>((ref) {
  final storage = ref.watch(tokenStorageProvider);
  return AuthStateNotifier(storage);
});

/// Convenience selector — `ref.watch(isAuthenticatedProvider)` instead
/// of `ref.watch(authStateProvider).isAuthenticated`.
final isAuthenticatedProvider = Provider<bool>(
  (ref) => ref.watch(authStateProvider).isAuthenticated,
);
