import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/location/device_location_service.dart';
import '../data/auth_repository.dart';

/// Pushes the device's current coordinates to `PUT /auth/me/location`
/// so the backend can center the home feed and nearby-professionals
/// queries on where the user actually is.
///
/// Called once from the splash screen after the session has been
/// restored. The update is fire-and-forget — a failure here must not
/// block the user's entry into the app, because the home screen still
/// renders fine even if the server never learned about this session's
/// coordinates.
class LocationSyncNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Looks up the device's GPS fix (falls back to the user's cached
  /// coordinates when no GPS plugin is wired up), then PUTs the result
  /// and updates the cached [AuthUser] with whatever the server echoes
  /// back. No-op when the user is signed out.
  Future<void> syncOnAppOpen() async {
    final auth = ref.read(authStateProvider);
    if (!auth.isAuthenticated) return;

    final device = ref.read(deviceLocationServiceProvider);

    double? latitude;
    double? longitude;

    final fix = await device.currentPosition();
    if (fix != null) {
      latitude = fix.latitude;
      longitude = fix.longitude;
    } else {
      latitude = auth.currentUser?.latitude;
      longitude = auth.currentUser?.longitude;
    }

    if (latitude == null || longitude == null) {
      // Nothing to send yet — user has no saved location and the
      // device location plugin isn't wired up. The backend already
      // has whatever default it inferred at registration time.
      return;
    }

    state = const AsyncLoading();
    final result = await ref.read(authRepositoryProvider).updateLocation(
          latitude: latitude,
          longitude: longitude,
          governorateId: auth.currentUser?.governorateId,
        );
    state = result.when(
      success: (user) {
        ref.read(authStateProvider.notifier).setUser(user);
        return const AsyncData<void>(null);
      },
      failure: (e) => AsyncError<void>(e, StackTrace.current),
    );
  }
}

final locationSyncProvider =
    NotifierProvider<LocationSyncNotifier, AsyncValue<void>>(
  LocationSyncNotifier.new,
);
