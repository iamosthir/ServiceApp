import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../data/home_repository.dart';
import '../data/models/governorate_model.dart';
import '../data/models/home_feed.dart';
import '../data/models/nearby_professional_model.dart';

/// Primary home feed — banners + featured categories + the initial
/// nearby list. Fetches `GET /home` once and falls back to `GET /banners`
/// when the home response comes back with no banners attached.
///
/// Independent of the currently selected governorate: switching chips
/// re-fetches only the nearby list via [nearbyProfessionalsProvider],
/// so banners and categories stay cached between chip taps.
final homeFeedProvider = FutureProvider<HomeFeed>((ref) async {
  final repo = ref.watch(homeRepositoryProvider);
  final result = await repo.fetchHome();

  final feed = result.when(
    success: (data) => data,
    failure: (e) => throw e,
  );

  if (feed.banners.isNotEmpty) return feed;

  // Home returned no banners — try the public /banners endpoint.
  // Failures here are swallowed: the home screen is still usable
  // without the banner carousel, and the fallback is best-effort.
  final fallback = await repo.fetchBanners();
  return fallback.when(
    success: (banners) => feed.copyWith(banners: banners),
    failure: (_) => feed,
  );
});

/// Full governorates list for the location chips. Cached for the life
/// of the home screen — governorates don't change at runtime.
final governoratesProvider =
    FutureProvider<List<GovernorateModel>>((ref) async {
  final repo = ref.watch(homeRepositoryProvider);
  final result = await repo.fetchGovernorates();
  return result.when(
    success: (data) => data,
    failure: (e) => throw e,
  );
});

/// Currently selected location chip. `null` means "use the default set
/// by the backend from the user's saved location" — in that case the
/// nearby list comes straight from `GET /home.nearby_professionals`
/// rather than re-hitting `GET /professionals/nearby`.
final selectedGovernorateProvider =
    StateProvider<GovernorateModel?>((ref) => null);

/// Nearby professionals for the currently selected location.
///
/// - When no chip is selected, reuses [homeFeedProvider]'s nearby list
///   so we don't fire a redundant request on first load.
/// - When a chip is selected, fetches `GET /professionals/nearby`
///   centered on that governorate's lat/lng.
///
/// Any `Failure` becomes an empty list so the rest of the home screen
/// keeps working; the UI renders an empty-state for this section only.
final nearbyProfessionalsProvider =
    FutureProvider<List<NearbyProfessionalModel>>((ref) async {
  final selected = ref.watch(selectedGovernorateProvider);

  if (selected == null) {
    final feed = await ref.watch(homeFeedProvider.future);
    return feed.nearbyProfessionals;
  }

  final repo = ref.watch(homeRepositoryProvider);
  final result = await repo.fetchNearbyProfessionals(
    lat: selected.latitude,
    lng: selected.longitude,
  );
  return result.when(
    success: (data) => data,
    failure: (_) => const <NearbyProfessionalModel>[],
  );
});

/// Derived selector — the first name to display in the greeting
/// section. Uses the signed-in user's full name from auth state, or
/// an empty string when no user is loaded yet.
final homeGreetingNameProvider = Provider<String>((ref) {
  final user = ref.watch(authStateProvider).currentUser;
  final full = user?.fullName?.trim();
  if (full == null || full.isEmpty) return '';
  final parts = full.split(RegExp(r'\s+'));
  return parts.first;
});

/// Convenience helper used by the home screen pull-to-refresh. Invalidates
/// every async provider that backs the home layout so the next read
/// hits the network.
Future<void> refreshHome(WidgetRef ref) async {
  ref.invalidate(homeFeedProvider);
  ref.invalidate(governoratesProvider);
  ref.invalidate(nearbyProfessionalsProvider);
  await Future.wait([
    ref.read(homeFeedProvider.future),
    ref.read(governoratesProvider.future),
  ]);
}

