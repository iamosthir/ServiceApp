import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../core/config/app_config.dart';

/// Thin wrapper around `maps.googleapis.com/maps/api/directions/json`.
/// Standalone Dio instance — we don't want the Laravel auth interceptor
/// attaching bearer tokens to a Google endpoint.
///
/// Returns the decoded `overview_polyline` as a list of LatLngs, or an
/// empty list if the API refuses the request (ZERO_RESULTS, quota,
/// disabled API). Empty list means the map simply won't draw a route —
/// the markers still render.
class DirectionsService {
  DirectionsService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;
  static const _endpoint =
      'https://maps.googleapis.com/maps/api/directions/json';

  Future<List<LatLng>> fetchRoute(LatLng origin, LatLng destination) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        _endpoint,
        queryParameters: {
          'origin': '${origin.latitude},${origin.longitude}',
          'destination': '${destination.latitude},${destination.longitude}',
          'mode': 'driving',
          'key': AppConfig.googleMapsApiKey,
        },
      );
      final data = res.data ?? const <String, dynamic>{};
      final status = data['status'] as String?;
      if (status != 'OK') {
        debugPrint(
          '[TRACK/route] Directions status=$status '
          'message=${data['error_message']}',
        );
        return const [];
      }
      final routes = data['routes'];
      if (routes is! List || routes.isEmpty) return const [];
      final overview =
          (routes.first as Map<String, dynamic>)['overview_polyline'];
      if (overview is! Map<String, dynamic>) return const [];
      final encoded = overview['points'] as String?;
      if (encoded == null || encoded.isEmpty) return const [];
      final points = _decodePolyline(encoded);
      debugPrint('[TRACK/route] decoded ${points.length} points');
      return points;
    } catch (e) {
      debugPrint('[TRACK/route] fetch failed: $e');
      return const [];
    }
  }

  // Google's encoded polyline algorithm format — same as used by
  // overview_polyline / routes[i].legs[j].steps[k].polyline.
  static List<LatLng> _decodePolyline(String encoded) {
    final poly = <LatLng>[];
    int index = 0;
    int lat = 0;
    int lng = 0;
    while (index < encoded.length) {
      int b;
      int shift = 0;
      int result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      final dlat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lat += dlat;
      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      final dlng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lng += dlng;
      poly.add(LatLng(lat / 1e5, lng / 1e5));
    }
    return poly;
  }
}

final directionsServiceProvider = Provider<DirectionsService>((ref) {
  return DirectionsService();
});
