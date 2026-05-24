import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/location/device_location_service.dart';
import '../../service_requests/data/models/order_status.dart';
import '../../service_requests/data/models/service_request_model.dart';
import '../../service_requests/providers/service_request_provider.dart';
import '../data/tracking_repository.dart';

/// Professional-side GPS publisher.
///
/// While the signed-in professional has an active service request in
/// `on_the_way` or `in_progress`, this controller keeps a `geolocator`
/// stream open and POSTs each fix to `/tracking/{uuid}/update` no faster
/// than once every [_minPostInterval] (currently 6 s — matches the brief's
/// 5–10 s target and the backend's 20 req/min rate limit with headroom).
///
/// The controller is reactive: it watches [currentActiveOrderProvider] and
/// [authStateProvider] and starts / stops the GPS stream automatically as
/// the active order's status crosses the publish threshold or the user
/// signs out. Permission failures are absorbed silently — the publisher
/// idles and tries again on the next status transition rather than
/// surfacing a snackbar from a non-UI provider.
class ProfessionalTrackingController {
  ProfessionalTrackingController({
    required this.ref,
    required this.locationService,
    required this.repository,
  });

  final Ref ref;
  final DeviceLocationService locationService;
  final TrackingRepository repository;

  StreamSubscription<DeviceCoordinates>? _gpsSub;
  String? _activeUuid;
  DateTime? _lastPostAt;
  bool _disposed = false;

  /// 5–10 s upper bound from the brief. We pick the conservative end so
  /// a single rogue device can't burn through the rate limit on its own.
  static const Duration _minPostInterval = Duration(seconds: 6);

  /// Hook called by [professionalTrackingControllerProvider] every time
  /// the active order or auth state changes. Decides whether to (re)start
  /// or stop the GPS stream based on the current snapshot.
  Future<void> reconcile(ServiceRequestModel? order) async {
    if (_disposed) return;
    final auth = ref.read(authStateProvider);
    final isProfessional = auth.currentUser?.isProfessional ?? false;
    final shouldPublish = auth.isAuthenticated &&
        isProfessional &&
        order != null &&
        (order.status == OrderStatus.onTheWay ||
            order.status == OrderStatus.inProgress);

    if (!shouldPublish) {
      await _stop();
      return;
    }

    if (_activeUuid == order.uuid && _gpsSub != null) {
      // Same order, stream already running — nothing to do.
      return;
    }

    await _stop();
    _activeUuid = order.uuid;
    await _start();
  }

  Future<void> _start() async {
    final granted = await locationService.ensurePermission();
    if (!granted || _disposed) return;
    _gpsSub = locationService
        .positionStream(distanceFilterMeters: 5)
        .listen(_onPosition, onError: (_) {
      // Non-fatal — keep the subscription alive; the next reconcile will
      // restart it cleanly if the platform actually killed the stream.
    });
  }

  Future<void> _stop() async {
    await _gpsSub?.cancel();
    _gpsSub = null;
    _activeUuid = null;
    _lastPostAt = null;
  }

  Future<void> _onPosition(DeviceCoordinates fix) async {
    final uuid = _activeUuid;
    if (uuid == null) return;

    // Wall-clock throttle on top of the geolocator's distance filter, so
    // even a fast walk can't push more than ~10 updates per minute.
    final now = DateTime.now();
    if (_lastPostAt != null &&
        now.difference(_lastPostAt!) < _minPostInterval) {
      return;
    }
    _lastPostAt = now;

    await repository.pushLocation(
      requestUuid: uuid,
      latitude: fix.latitude,
      longitude: fix.longitude,
      heading: fix.heading,
      speed: fix.speed,
      recordedAt: fix.recordedAt ?? now.toUtc(),
    );
  }

  Future<void> dispose() async {
    _disposed = true;
    await _stop();
  }
}

/// Always-on controller. The app shell reads this provider from a hidden
/// `_SessionBootstrap` widget so the controller stays alive for the whole
/// session — the controller itself watches the active order and reacts.
final professionalTrackingControllerProvider =
    Provider<ProfessionalTrackingController>((ref) {
  final controller = ProfessionalTrackingController(
    ref: ref,
    locationService: ref.read(deviceLocationServiceProvider),
    repository: ref.read(trackingRepositoryProvider),
  );

  // React to active-order changes. Using `listen` instead of `watch` keeps
  // the controller from being torn down on every state push.
  ref.listen<AsyncValue<ServiceRequestModel?>>(
    currentActiveOrderProvider,
    (_, next) {
      next.whenData(controller.reconcile);
    },
    fireImmediately: true,
  );

  // React to login / logout — when the user signs out we want the GPS
  // stream killed immediately, even if the active order cache is stale.
  ref.listen(
    authStateProvider,
    (previous, next) {
      final order = ref.read(currentActiveOrderProvider).valueOrNull;
      controller.reconcile(order);
    },
  );

  ref.onDispose(controller.dispose);
  return controller;
});
