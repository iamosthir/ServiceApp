import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/favorites_repository.dart';

// ─── Favorites List State ────────────────────────────────────────────

class FavoritesListState {
  final List<FavoriteModel> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final bool isLoadingMore;

  const FavoritesListState({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    this.isLoadingMore = false,
  });

  bool get hasNextPage => currentPage < lastPage;

  FavoritesListState copyWith({
    List<FavoriteModel>? items,
    int? currentPage,
    int? lastPage,
    int? total,
    bool? isLoadingMore,
  }) {
    return FavoritesListState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

// ─── Filter ──────────────────────────────────────────────────────────

final favoritesFilterProvider = StateProvider<FavorableType?>((ref) => null);

// ─── Favorites List Notifier ─────────────────────────────────────────

class FavoritesListNotifier
    extends AutoDisposeAsyncNotifier<FavoritesListState> {
  @override
  Future<FavoritesListState> build() {
    final filter = ref.watch(favoritesFilterProvider);
    return _fetchPage(page: 1, type: filter);
  }

  Future<FavoritesListState> _fetchPage({
    required int page,
    FavorableType? type,
  }) async {
    final repo = ref.read(favoritesRepositoryProvider);
    final result = await repo.listFavorites(page: page, type: type);
    return result.when(
      success: (resp) => FavoritesListState(
        items: resp.favorites,
        currentPage: resp.meta.currentPage,
        lastPage: resp.meta.lastPage,
        total: resp.meta.total,
      ),
      failure: (error) => throw error,
    );
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || current.isLoadingMore || !current.hasNextPage) return;

    state = AsyncData(current.copyWith(isLoadingMore: true));

    final filter = ref.read(favoritesFilterProvider);
    final repo = ref.read(favoritesRepositoryProvider);
    final result = await repo.listFavorites(
      page: current.currentPage + 1,
      type: filter,
    );

    result.when(
      success: (resp) {
        state = AsyncData(current.copyWith(
          items: [...current.items, ...resp.favorites],
          currentPage: resp.meta.currentPage,
          lastPage: resp.meta.lastPage,
          total: resp.meta.total,
          isLoadingMore: false,
        ));
      },
      failure: (_) {
        state = AsyncData(current.copyWith(isLoadingMore: false));
      },
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    final filter = ref.read(favoritesFilterProvider);
    state = await AsyncValue.guard(() => _fetchPage(page: 1, type: filter));
  }

  /// Optimistically remove a favorite from the list.
  void removeOptimistic(int favoriteId) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(
      items: current.items.where((f) => f.id != favoriteId).toList(),
      total: (current.total - 1).clamp(0, current.total),
    ));
  }
}

final favoritesListProvider = AutoDisposeAsyncNotifierProvider<
    FavoritesListNotifier, FavoritesListState>(
  FavoritesListNotifier.new,
);

// ─── Favorite Toggle ─────────────────────────────────────────────────

/// Tracks the favorite state per entity (type + id).
/// Value is the favorite record ID (non-null = favorited).
class FavoriteToggleState {
  final bool isFavorited;
  final int? favoriteId;
  final bool isLoading;

  const FavoriteToggleState({
    this.isFavorited = false,
    this.favoriteId,
    this.isLoading = false,
  });
}

class FavoriteToggleKey {
  final FavorableType type;
  final int entityId;

  const FavoriteToggleKey({required this.type, required this.entityId});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FavoriteToggleKey &&
          type == other.type &&
          entityId == other.entityId;

  @override
  int get hashCode => Object.hash(type, entityId);
}

/// Per-entity favorite toggle notifier.
/// Use this on detail screens for optimistic toggle with backend sync.
class FavoriteToggleNotifier
    extends AutoDisposeFamilyAsyncNotifier<FavoriteToggleState, FavoriteToggleKey> {
  @override
  Future<FavoriteToggleState> build(FavoriteToggleKey arg) async {
    // Start with unknown state — detail screen should seed this.
    return const FavoriteToggleState();
  }

  /// Seed the initial state from a detail response's `is_favorite` flag.
  void seed({required bool isFavorited, int? favoriteId}) {
    state = AsyncData(FavoriteToggleState(
      isFavorited: isFavorited,
      favoriteId: favoriteId,
    ));
  }

  Future<void> toggle() async {
    final current = state.valueOrNull;
    if (current == null || current.isLoading) return;

    final repo = ref.read(favoritesRepositoryProvider);

    if (current.isFavorited && current.favoriteId != null) {
      // Optimistic unfavorite
      state = AsyncData(FavoriteToggleState(
        isFavorited: false,
        favoriteId: null,
        isLoading: true,
      ));

      final result = await repo.removeFavorite(current.favoriteId!);
      result.when(
        success: (_) {
          state = const AsyncData(FavoriteToggleState(
            isFavorited: false,
            favoriteId: null,
          ));
          // Refresh favorites list if it's alive.
          if (ref.exists(favoritesListProvider)) {
            ref.read(favoritesListProvider.notifier).removeOptimistic(
                  current.favoriteId!,
                );
          }
        },
        failure: (_) {
          // Revert
          state = AsyncData(FavoriteToggleState(
            isFavorited: true,
            favoriteId: current.favoriteId,
          ));
        },
      );
    } else {
      // Optimistic favorite
      state = const AsyncData(FavoriteToggleState(
        isFavorited: true,
        isLoading: true,
      ));

      final result = await repo.addFavorite(
        favorableType: arg.type,
        favorableId: arg.entityId,
      );
      result.when(
        success: (fav) {
          state = AsyncData(FavoriteToggleState(
            isFavorited: true,
            favoriteId: fav.id,
          ));
          // Invalidate the favorites list so it refetches.
          ref.invalidate(favoritesListProvider);
        },
        failure: (_) {
          // Revert
          state = const AsyncData(FavoriteToggleState(
            isFavorited: false,
          ));
        },
      );
    }
  }
}

final favoriteToggleProvider = AutoDisposeAsyncNotifierProvider.family<
    FavoriteToggleNotifier, FavoriteToggleState, FavoriteToggleKey>(
  FavoriteToggleNotifier.new,
);
