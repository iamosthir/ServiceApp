/// Canonical names for the Laravel broadcast events the client listens
/// to. Centralised so a server-side rename is a single-file change
/// here, not a grep-and-pray across every feature.
///
/// Names match the `broadcastAs()` values on the backend Events.
/// `RealtimeService` strips any leading `.` and the namespace prefix
/// Pusher puts on the wire, so we store the short form here.
abstract final class WsEvents {
  WsEvents._();

  // Chat — broadcast on `private-conversation.{uuid}`.
  static const String messageSent = 'message.sent';

  // Service requests — broadcast on `private-user.{id}` and
  // `private-service-request.{uuid}`.
  static const String serviceRequestCreated = 'service-request.created';
  static const String serviceRequestAccepted = 'service-request.accepted';
  static const String serviceRequestStatusChanged =
      'service-request.status-changed';
  static const String professionalArrived = 'professional.arrived';

  // Tracking — broadcast on `private-service-request.{uuid}`.
  static const String professionalLocationUpdated =
      'professional.location-updated';
}
