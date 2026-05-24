import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/websocket/realtime_provider.dart';
import '../../service_requests/providers/service_request_provider.dart';
import '../data/models/tracking_models.dart';
import '../data/tracking_repository.dart';

/// Customer-side: real-time location of the professional handling the
/// service request identified by [uuid]. The provider:
///
///   1. Seeds itself with `GET /tracking/{uuid}/latest` so the UI has
///      something to show before the first WebSocket frame lands.
///   2. Subscribes to `private-service-request.{uuid}` via the shared
///      [RealtimeService].
///   3. Yields a fresh [LocationUpdate] every time
///      `professional.location-updated` fires, with `eta_minutes` and
///      `distance_km` from the broadcast payload.
///
/// Family-keyed by request UUID so two simultaneous tracking screens
/// (e.g. a customer with overlapping orders) get independent streams.
final liveTrackingProvider =
    StreamProvider.family<LocationUpdate, String>((ref, uuid) async* {
  // Make sure the WebSocket session is alive. `realtimeSessionProvider`
  // is a void-returning Provider whose only job is to keep the
  // connection in sync with auth state — reading it forces it to stay
  // alive while anything is watching live tracking.
  ref.watch(realtimeSessionProvider);

  final repo = ref.watch(trackingRepositoryProvider);
  final realtime = ref.watch(realtimeServiceProvider);

  debugPrint('[TRACK/live] provider start uuid=$uuid');

  // Seed with the latest known position from REST. Failures don't kill
  // the stream — we still want to deliver WebSocket frames if the seed
  // request 404s (e.g. the professional hasn't started moving yet).
  final seed = await repo.latest(uuid);
  LocationUpdate? current = seed.dataOrNull;
  debugPrint(
    '[TRACK/live] seed uuid=$uuid hasData=${current != null} '
    'lat=${current?.latitude} lng=${current?.longitude}',
  );
  if (current != null) yield current;

  final stream = realtime.subscribeToServiceRequest(uuid);
  debugPrint('[TRACK/live] subscribed private-service-request.$uuid');

  final sub = stream.listen((update) {
    debugPrint(
      '[TRACK/live] WS professional.location-updated uuid=$uuid '
      'lat=${update.latitude} lng=${update.longitude} '
      'eta=${update.etaMinutes} dist=${update.distanceKm}',
    );
    current = update;
  });

  ref.onDispose(() {
    sub.cancel();
  });

  yield* stream;
});

/// One-shot stream of `professional.arrived` events. Customers wire a
/// `ref.listen` on this from the order tracking screen to show an
/// arrival dialog. Multiple events can fire in pathological cases
/// (server retry), so the consumer should be idempotent.
final professionalArrivalProvider =
    StreamProvider.family<ProfessionalArrivalEvent, String>((ref, uuid) {
  ref.watch(realtimeSessionProvider);
  final realtime = ref.watch(realtimeServiceProvider);
  return realtime.serviceRequestArrivalStream(uuid);
});

/// `service-request.status-changed` stream. The order detail provider
/// is invalidated for the affected uuid so the screen re-fetches with
/// the new status; downstream listeners (chips, stepper) react
/// automatically.
final serviceRequestStatusStreamProvider =
    StreamProvider.family<ServiceRequestStatusChange, String>((ref, uuid) {
  ref.watch(realtimeSessionProvider);
  final realtime = ref.watch(realtimeServiceProvider);
  final controller = StreamController<ServiceRequestStatusChange>();
  final sub = realtime.serviceRequestStatusStream(uuid).listen((change) {
    if (!controller.isClosed) controller.add(change);
    // Force the order detail to refetch with the new authoritative status.
    ref.invalidate(orderDetailProvider(uuid));
  });

  ref.onDispose(() {
    sub.cancel();
    controller.close();
  });

  return controller.stream;
});
