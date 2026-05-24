import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

/// Minimal abstraction over the device's GPS. Keeping the provider
/// behind an interface means the rest of the app never imports a
/// platform plugin directly — tests can swap in a fake by overriding
/// [deviceLocationServiceProvider].
abstract class DeviceLocationService {
  /// Returns the latest fix from the device, or `null` when the user
  /// has not granted permission, services are off, or the request fails.
  Future<DeviceCoordinates?> currentPosition();

  /// Continuous fix stream used by the professional tracking publisher.
  /// [distanceFilterMeters] suppresses updates smaller than that delta so
  /// callers don't get spammed while standing still. The platform decides
  /// when to actually emit; pair it with a wall-clock throttle for a
  /// hard upper bound on POST frequency.
  Stream<DeviceCoordinates> positionStream({int distanceFilterMeters = 10});

  /// Asks the OS for foreground location permission. Returns true when
  /// the user has granted at least `whileInUse`. Idempotent — safe to
  /// call repeatedly.
  Future<bool> ensurePermission();
}

class DeviceCoordinates {
  final double latitude;
  final double longitude;
  final double? heading;
  final double? speed;
  final DateTime? recordedAt;

  const DeviceCoordinates({
    required this.latitude,
    required this.longitude,
    this.heading,
    this.speed,
    this.recordedAt,
  });
}

/// `geolocator`-backed implementation. All public methods swallow
/// exceptions and return a benign result so the rest of the app never
/// crashes on a denied permission, a powered-off GPS chip, or a missing
/// platform plugin in tests.
class GeolocatorDeviceLocationService implements DeviceLocationService {
  const GeolocatorDeviceLocationService();

  @override
  Future<DeviceCoordinates?> currentPosition() async {
    try {
      if (!await ensurePermission()) return null;
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      return _toCoordinates(position);
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<DeviceCoordinates> positionStream({int distanceFilterMeters = 10}) {
    final controller = StreamController<DeviceCoordinates>();
    StreamSubscription<Position>? sub;

    Future<void> start() async {
      try {
        if (!await ensurePermission()) {
          await controller.close();
          return;
        }
        sub = Geolocator.getPositionStream(
          locationSettings: LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: distanceFilterMeters,
          ),
        ).listen(
          (position) {
            if (!controller.isClosed) {
              controller.add(_toCoordinates(position));
            }
          },
          onError: (_) {
            // Errors are non-fatal — the publisher will keep the
            // subscription alive and try again on the next tick.
          },
        );
      } catch (_) {
        await controller.close();
      }
    }

    controller.onListen = start;
    controller.onCancel = () async {
      await sub?.cancel();
      sub = null;
    };

    return controller.stream;
  }

  @override
  Future<bool> ensurePermission() async {
    try {
      final servicesEnabled = await Geolocator.isLocationServiceEnabled();
      if (!servicesEnabled) return false;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      return permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
    } catch (_) {
      return false;
    }
  }

  DeviceCoordinates _toCoordinates(Position p) => DeviceCoordinates(
        latitude: p.latitude,
        longitude: p.longitude,
        heading: p.heading,
        speed: p.speed,
        recordedAt: p.timestamp,
      );
}

final deviceLocationServiceProvider = Provider<DeviceLocationService>(
  (_) => const GeolocatorDeviceLocationService(),
);
