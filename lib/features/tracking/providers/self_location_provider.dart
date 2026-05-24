import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/location/device_location_service.dart';

/// Live GPS stream for the signed-in viewer, used by the tracking map to
/// draw the "you are here" marker on either the customer or professional
/// side. Independent of [ProfessionalTrackingController] (which publishes
/// upstream): this provider only reads fixes for the local UI.
///
/// Auto-disposes when the tracking screen closes so the GPS chip isn't
/// kept awake longer than necessary. Permission denial or platform errors
/// yield an empty stream rather than throwing, matching the graceful
/// degradation pattern used elsewhere in the app.
final selfLocationStreamProvider =
    StreamProvider.autoDispose<DeviceCoordinates>((ref) async* {
  debugPrint('[TRACK/self] provider start — requesting permission');
  final svc = ref.watch(deviceLocationServiceProvider);
  final granted = await svc.ensurePermission();
  debugPrint('[TRACK/self] permission granted=$granted');
  if (!granted) return;
  await for (final fix in svc.positionStream(distanceFilterMeters: 5)) {
    debugPrint(
      '[TRACK/self] fix lat=${fix.latitude} lng=${fix.longitude}',
    );
    yield fix;
  }
});
