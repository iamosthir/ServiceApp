import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/base_repository.dart';
import '../../../core/models/api_response.dart';
import 'models/tracking_models.dart';

/// Repository for the `Tracking` folder of the "Hirfli API v1" Postman
/// collection. Three endpoints, all keyed by service-request UUID:
///
///   - `POST /tracking/{uuid}/update`  — professional pushes a fresh fix
///   - `GET  /tracking/{uuid}/latest`  — customer asks for the current pos
///   - `GET  /tracking/{uuid}/history` — full breadcrumb trail
///
/// Note the asymmetry between request and response: the update endpoint
/// accepts `latitude`/`longitude` keys while the latest endpoint returns
/// `lat`/`lng`. [LocationUpdate] handles both conventions.
class TrackingRepository extends BaseRepository {
  TrackingRepository(super.dio);

  /// `POST /tracking/{requestUuid}/update`. Backend rate-limits this to
  /// 20 requests per minute per professional, which comfortably fits the
  /// 5–10 second cadence of the publisher.
  ///
  /// [recordedAt] defaults to the device's current UTC time, but callers
  /// can override when buffering offline samples.
  Future<Result<LocationUpdate>> pushLocation({
    required String requestUuid,
    required double latitude,
    required double longitude,
    double? heading,
    double? speed,
    DateTime? recordedAt,
  }) {
    return post<LocationUpdate>(
      ApiEndpoints.tracking.update(requestUuid),
      data: {
        'latitude': latitude,
        'longitude': longitude,
        'heading': ?heading,
        'speed': ?speed,
        'recorded_at': (recordedAt ?? DateTime.now().toUtc()).toIso8601String(),
      },
      mapper: (json) =>
          LocationUpdate.fromUpdateResponse(json as Map<String, dynamic>),
    );
  }

  /// `GET /tracking/{requestUuid}/latest`. Returns null-shaped data with
  /// zeroed coordinates when the professional has never published — the
  /// caller should treat zero-zero as "unknown".
  Future<Result<LocationUpdate>> latest(String requestUuid) {
    return get<LocationUpdate>(
      ApiEndpoints.tracking.latest(requestUuid),
      mapper: (json) =>
          LocationUpdate.fromLatestResponse(json as Map<String, dynamic>),
    );
  }

  /// `GET /tracking/{requestUuid}/history`. Returns the breadcrumb trail
  /// in chronological order; useful for drawing the route polyline once a
  /// real map widget replaces the mock canvas.
  Future<Result<List<LocationUpdate>>> history(String requestUuid) {
    return get<List<LocationUpdate>>(
      ApiEndpoints.tracking.history(requestUuid),
      mapper: (json) {
        if (json is! List) return const <LocationUpdate>[];
        return json
            .whereType<Map<String, dynamic>>()
            .map(LocationUpdate.fromHistoryEntry)
            .toList(growable: false);
      },
    );
  }
}

final trackingRepositoryProvider = Provider<TrackingRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return TrackingRepository(dio);
});
