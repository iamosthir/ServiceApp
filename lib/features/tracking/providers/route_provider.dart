import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../data/directions_service.dart';

/// Endpoint pair keyed for [routePolylineProvider]. Quantizing to three
/// decimals (~110m at the equator) means the pro's second-by-second GPS
/// ticks collapse onto the same key, so we don't hammer the Directions
/// API every frame. New fetch only when either end actually moves to a
/// new ~100m cell.
typedef RouteKey = ({
  double oLat,
  double oLng,
  double dLat,
  double dLng,
});

RouteKey quantizeRouteKey(LatLng origin, LatLng destination) {
  double q(double v) => (v * 1000).roundToDouble() / 1000;
  return (
    oLat: q(origin.latitude),
    oLng: q(origin.longitude),
    dLat: q(destination.latitude),
    dLng: q(destination.longitude),
  );
}

final routePolylineProvider = FutureProvider.autoDispose
    .family<List<LatLng>, RouteKey>((ref, key) async {
  final svc = ref.watch(directionsServiceProvider);
  return svc.fetchRoute(
    LatLng(key.oLat, key.oLng),
    LatLng(key.dLat, key.dLng),
  );
});
