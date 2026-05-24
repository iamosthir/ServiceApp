/// Models for the Hirfli tracking module. Sourced from the
/// "Hirfli API v1" Postman collection — see the Tracking folder for the
/// canonical request / response shapes.
///
/// Note the field name drift between endpoints:
///   - `POST /tracking/{uuid}/update`   → `latitude` / `longitude`
///   - `GET  /tracking/{uuid}/latest`   → `lat` / `lng` (nested under `position`)
///   - `GET  /tracking/{uuid}/history`  → `latitude` / `longitude`
///   - WebSocket `ProfessionalLocationUpdated` → `lat` / `lng`
///
/// [LocationUpdate.fromJson] accepts both naming conventions so feature
/// code can stay agnostic.
class LocationUpdate {
  final double latitude;
  final double longitude;
  final double? heading;
  final double? speed;
  final DateTime? recordedAt;
  final double? distanceKm;
  final double? etaMinutes;

  const LocationUpdate({
    required this.latitude,
    required this.longitude,
    this.heading,
    this.speed,
    this.recordedAt,
    this.distanceKm,
    this.etaMinutes,
  });

  /// `POST /tracking/{uuid}/update` returns
  /// `{ track: {...}, distance_km, eta_minutes }`.
  factory LocationUpdate.fromUpdateResponse(Map<String, dynamic> json) {
    final track = json['track'] is Map<String, dynamic>
        ? json['track'] as Map<String, dynamic>
        : json;
    return LocationUpdate(
      latitude: _readLat(track) ?? 0,
      longitude: _readLng(track) ?? 0,
      heading: _asDouble(track['heading']),
      speed: _asDouble(track['speed']),
      recordedAt: _asDate(track['recorded_at']),
      distanceKm: _asDouble(json['distance_km']),
      etaMinutes: _asDouble(json['eta_minutes']),
    );
  }

  /// `GET /tracking/{uuid}/latest` returns
  /// `{ position: { lat, lng, ... }, distance_km, eta_minutes }`.
  factory LocationUpdate.fromLatestResponse(Map<String, dynamic> json) {
    final position = json['position'] is Map<String, dynamic>
        ? json['position'] as Map<String, dynamic>
        : json;
    return LocationUpdate(
      latitude: _readLat(position) ?? 0,
      longitude: _readLng(position) ?? 0,
      heading: _asDouble(position['heading']),
      speed: _asDouble(position['speed']),
      recordedAt: _asDate(position['recorded_at']),
      distanceKm: _asDouble(json['distance_km']),
      etaMinutes: _asDouble(json['eta_minutes']),
    );
  }

  /// `GET /tracking/{uuid}/history` returns a flat array of position
  /// objects — no envelope, no ETA, no distance.
  factory LocationUpdate.fromHistoryEntry(Map<String, dynamic> json) {
    return LocationUpdate(
      latitude: _readLat(json) ?? 0,
      longitude: _readLng(json) ?? 0,
      heading: _asDouble(json['heading']),
      speed: _asDouble(json['speed']),
      recordedAt: _asDate(json['recorded_at']),
    );
  }

  /// WebSocket payload for `ProfessionalLocationUpdated`:
  /// `{ lat, lng, heading, speed, eta_minutes, distance_km }`.
  factory LocationUpdate.fromBroadcast(Map<String, dynamic> json) {
    return LocationUpdate(
      latitude: _readLat(json) ?? 0,
      longitude: _readLng(json) ?? 0,
      heading: _asDouble(json['heading']),
      speed: _asDouble(json['speed']),
      recordedAt: _asDate(json['recorded_at']) ?? _asDate(json['timestamp']),
      distanceKm: _asDouble(json['distance_km']),
      etaMinutes: _asDouble(json['eta_minutes']),
    );
  }

  LocationUpdate copyWith({
    double? distanceKm,
    double? etaMinutes,
  }) {
    return LocationUpdate(
      latitude: latitude,
      longitude: longitude,
      heading: heading,
      speed: speed,
      recordedAt: recordedAt,
      distanceKm: distanceKm ?? this.distanceKm,
      etaMinutes: etaMinutes ?? this.etaMinutes,
    );
  }
}

/// `ServiceRequestStatusChanged` broadcast payload. The new status is the
/// authoritative one — clients should treat the local cache as stale and
/// (where applicable) invalidate `orderDetailProvider` for the same uuid.
class ServiceRequestStatusChange {
  final String requestUuid;
  final String? oldStatus;
  final String newStatus;
  final DateTime? timestamp;

  const ServiceRequestStatusChange({
    required this.requestUuid,
    required this.oldStatus,
    required this.newStatus,
    this.timestamp,
  });

  factory ServiceRequestStatusChange.fromBroadcast(Map<String, dynamic> json) {
    return ServiceRequestStatusChange(
      requestUuid: json['request_uuid'] as String? ?? '',
      oldStatus: json['old_status'] as String?,
      newStatus: json['new_status'] as String? ?? '',
      timestamp: _asDate(json['timestamp']),
    );
  }
}

/// `ProfessionalArrived` broadcast payload — fired exactly once per request
/// when the professional confirms arrival on the customer's location.
class ProfessionalArrivalEvent {
  final String requestUuid;
  final String professionalName;
  final DateTime? arrivedAt;

  const ProfessionalArrivalEvent({
    required this.requestUuid,
    required this.professionalName,
    this.arrivedAt,
  });

  factory ProfessionalArrivalEvent.fromBroadcast(Map<String, dynamic> json) {
    return ProfessionalArrivalEvent(
      requestUuid: json['request_uuid'] as String? ?? '',
      professionalName: json['professional_name'] as String? ?? '',
      arrivedAt: _asDate(json['arrived_at']),
    );
  }
}

double? _readLat(Map<String, dynamic> json) =>
    _asDouble(json['lat']) ?? _asDouble(json['latitude']);

double? _readLng(Map<String, dynamic> json) =>
    _asDouble(json['lng']) ?? _asDouble(json['longitude']);

double? _asDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

DateTime? _asDate(dynamic value) {
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  if (value is DateTime) return value;
  return null;
}
