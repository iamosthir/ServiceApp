import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../service_requests/data/models/service_request_model.dart';
import '../providers/route_provider.dart';
import '../providers/self_location_provider.dart';
import '../providers/tracking_provider.dart';

/// Role-aware live tracking map.
///
/// Customer view  → own GPS + professional's live broadcast (rotated by
///                  heading when the payload provides it).
/// Professional view → own GPS + customer's pickup coordinates from the
///                     service request.
///
/// Camera fits both markers on first acquisition. Once the user pans the
/// map we stop auto-refitting; tapping the recenter button re-fits to the
/// current positions. Missing coordinates (permission denied, pro hasn't
/// published yet) degrade gracefully — the map centers on whichever
/// marker is available, and falls back to Baghdad if neither is ready.
class LiveMapView extends ConsumerStatefulWidget {
  final ServiceRequestModel order;

  const LiveMapView({super.key, required this.order});

  @override
  ConsumerState<LiveMapView> createState() => _LiveMapViewState();
}

enum _ViewerRole { customer, professional, unknown }

class _LiveMapViewState extends ConsumerState<LiveMapView> {
  GoogleMapController? _controller;

  /// Set once the user pans or zooms the map — suppresses auto-fit so we
  /// don't yank the viewport out from under their finger on every update.
  bool _userHasPanned = false;

  /// Tracks whether we've already fit the camera to *both* markers. The
  /// other party's first non-null position can arrive a frame or two
  /// after the map is created; this flag makes sure we refit exactly
  /// once when that happens.
  bool _hasFittedWithOther = false;

  // Baghdad — better than Null Island for the initial frame before any
  // real fix lands.
  static const LatLng _fallbackCenter = LatLng(33.3152, 44.3661);

  _ViewerRole _roleFor(AuthUser? user) {
    final me = user?.idAsInt;
    if (me == null) return _ViewerRole.unknown;
    if (widget.order.customer?.id == me) return _ViewerRole.customer;
    if (widget.order.professional?.id == me) return _ViewerRole.professional;
    return _ViewerRole.unknown;
  }

  Future<void> _fitBounds(LatLng? a, LatLng? b) async {
    final controller = _controller;
    if (controller == null) return;
    if (a == null && b == null) return;
    if (a == null || b == null) {
      final only = a ?? b!;
      await controller.animateCamera(CameraUpdate.newLatLngZoom(only, 15));
      return;
    }
    final bounds = LatLngBounds(
      southwest: LatLng(
        a.latitude < b.latitude ? a.latitude : b.latitude,
        a.longitude < b.longitude ? a.longitude : b.longitude,
      ),
      northeast: LatLng(
        a.latitude > b.latitude ? a.latitude : b.latitude,
        a.longitude > b.longitude ? a.longitude : b.longitude,
      ),
    );
    await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 64));
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final role = _roleFor(ref.watch(authStateProvider).currentUser);

    // Self marker — own GPS, same source for customer and pro views.
    final selfFix = ref.watch(selfLocationStreamProvider).valueOrNull;
    final LatLng? selfLatLng =
        selfFix != null ? LatLng(selfFix.latitude, selfFix.longitude) : null;

    // Other-party marker — differs by role.
    LatLng? otherLatLng;
    double? otherHeading;
    switch (role) {
      case _ViewerRole.customer:
        // Pro's live broadcast via WebSocket (seeded from /tracking/latest).
        final update = ref.watch(liveTrackingProvider(widget.order.uuid)).valueOrNull;
        if (update != null && (update.latitude != 0 || update.longitude != 0)) {
          otherLatLng = LatLng(update.latitude, update.longitude);
          otherHeading = update.heading;
        }
        break;
      case _ViewerRole.professional:
        final loc = widget.order.customerLocation;
        final lat = loc?.latitude;
        final lng = loc?.longitude;
        if (lat != null && lng != null) otherLatLng = LatLng(lat, lng);
        break;
      case _ViewerRole.unknown:
        break;
    }

    // Refit the camera exactly once when the other party's position
    // first becomes known. After that, let the user control the viewport
    // unless they tap the recenter button.
    if (_controller != null &&
        !_userHasPanned &&
        !_hasFittedWithOther &&
        otherLatLng != null) {
      _hasFittedWithOther = true;
      final a = selfLatLng;
      final b = otherLatLng;
      WidgetsBinding.instance.addPostFrameCallback((_) => _fitBounds(a, b));
    }

    final markers = <Marker>{};
    if (selfLatLng != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('self'),
          position: selfLatLng,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure,
          ),
          infoWindow: InfoWindow(title: l10n.trackingMarkerYou),
        ),
      );
    }
    if (otherLatLng != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('other'),
          position: otherLatLng,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueRose,
          ),
          rotation: otherHeading ?? 0,
          flat: otherHeading != null,
          anchor: otherHeading != null
              ? const Offset(0.5, 0.5)
              : const Offset(0.5, 1.0),
        ),
      );
    }

    final initialTarget = otherLatLng ?? selfLatLng ?? _fallbackCenter;

    // Directions polyline — fetched only when both endpoints are known.
    // Endpoints are quantized (~100m) inside the provider key so GPS
    // jitter doesn't trigger a new API call on every frame.
    final polylines = <Polyline>{};
    if (selfLatLng != null && otherLatLng != null) {
      final routeKey = quantizeRouteKey(selfLatLng, otherLatLng);
      final routePoints =
          ref.watch(routePolylineProvider(routeKey)).valueOrNull;
      if (routePoints != null && routePoints.length >= 2) {
        polylines.add(
          Polyline(
            polylineId: const PolylineId('route'),
            points: routePoints,
            color: AppColors.primary,
            width: 5,
            startCap: Cap.roundCap,
            endCap: Cap.roundCap,
            jointType: JointType.round,
          ),
        );
      }
    }

    debugPrint(
      '[TRACK/map] build role=$role self=$selfLatLng other=$otherLatLng '
      'markers=${(selfLatLng != null ? 1 : 0) + (otherLatLng != null ? 1 : 0)} '
      'polylines=${polylines.length} target=$initialTarget',
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 260,
        child: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: initialTarget,
                zoom: 14,
              ),
              markers: markers,
              polylines: polylines,
              myLocationEnabled: false,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              compassEnabled: false,
              liteModeEnabled: false,
              onCameraMoveStarted: () {
                if (!_userHasPanned) _userHasPanned = true;
              },
              onMapCreated: (controller) {
                debugPrint(
                  '[TRACK/map] onMapCreated self=$selfLatLng other=$otherLatLng',
                );
                _controller = controller;
                // Fit whatever we already have at map creation time. If
                // only self is known, the second fit fires when the other
                // marker first appears via the flag above.
                _fitBounds(selfLatLng, otherLatLng);
                if (otherLatLng != null) _hasFittedWithOther = true;
              },
            ),
            PositionedDirectional(
              bottom: 12,
              end: 12,
              child: _RecenterButton(
                onTap: () {
                  _userHasPanned = false;
                  _fitBounds(selfLatLng, otherLatLng);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecenterButton extends StatelessWidget {
  final VoidCallback onTap;

  const _RecenterButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: const SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            LucideIcons.navigation,
            size: 18,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
