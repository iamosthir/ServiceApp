import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../data/models/product_model.dart';
import '../data/models/store_model.dart';
import '../data/store_repository.dart';

// ─── Filter / sort state for the stores list ───────────────────────────

/// Chip selection on the marketplace landing screen. Maps to the
/// `store_type` and `sort_by` query parameters of `GET /stores`.
enum StoreListFilter {
  all,
  handmade,
  products, // non-handmade only — the API uses a single store_type value
  topRated;

  StoreType? get storeTypeParam {
    switch (this) {
      case StoreListFilter.handmade:
        return StoreType.handmade;
      case StoreListFilter.products:
        return StoreType.nonHandmade;
      case StoreListFilter.all:
      case StoreListFilter.topRated:
        return null;
    }
  }

  String? get sortByParam =>
      this == StoreListFilter.topRated ? 'rating' : null;
}

final storeListFilterProvider =
    StateProvider<StoreListFilter>((ref) => StoreListFilter.all);

// ─── Stores list (paginated, infinite scroll) ──────────────────────────

class StoreListState {
  final List<StoreModel> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final bool isLoadingMore;

  const StoreListState({
    this.items = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
    this.isLoadingMore = false,
  });

  bool get hasNextPage => currentPage < lastPage;

  StoreListState copyWith({
    List<StoreModel>? items,
    int? currentPage,
    int? lastPage,
    int? total,
    bool? isLoadingMore,
  }) {
    return StoreListState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class StoreListNotifier extends AutoDisposeAsyncNotifier<StoreListState> {
  @override
  Future<StoreListState> build() async {
    // Re-fetch first page whenever the filter chip changes.
    final filter = ref.watch(storeListFilterProvider);
    return _fetchPage(page: 1, filter: filter);
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null) return;
    if (current.isLoadingMore) return;
    if (!current.hasNextPage) return;

    state = AsyncData(current.copyWith(isLoadingMore: true));

    final filter = ref.read(storeListFilterProvider);
    try {
      final next = await _fetchPage(
        page: current.currentPage + 1,
        filter: filter,
      );
      state = AsyncData(
        StoreListState(
          items: [...current.items, ...next.items],
          currentPage: next.currentPage,
          lastPage: next.lastPage,
          total: next.total,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      // Keep the existing items, drop the spinner — the user can scroll
      // again to retry without losing the visible list.
      state = AsyncData(current.copyWith(isLoadingMore: false));
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<StoreListState> _fetchPage({
    required int page,
    required StoreListFilter filter,
  }) async {
    final repo = ref.read(storeRepositoryProvider);
    final result = await repo.listStores(
      storeType: filter.storeTypeParam,
      sortBy: filter.sortByParam,
      page: page,
      perPage: 15,
    );
    return result.when(
      success: (paged) => StoreListState(
        items: paged.data,
        currentPage: paged.meta.currentPage,
        lastPage: paged.meta.lastPage,
        total: paged.meta.total,
      ),
      failure: (e) => throw e,
    );
  }
}

final storeListProvider =
    AutoDisposeAsyncNotifierProvider<StoreListNotifier, StoreListState>(
  StoreListNotifier.new,
);

// ─── Store detail ──────────────────────────────────────────────────────

/// `GET /stores/{slug}` — used by the store detail screen header.
final storeDetailProvider =
    AutoDisposeFutureProvider.family<StoreModel, String>((ref, slug) async {
  final repo = ref.watch(storeRepositoryProvider);
  final result = await repo.showStore(slug);
  return result.when(
    success: (data) => data,
    failure: (e) => throw e,
  );
});

// ─── My store ─────────────────────────────────────────────────────────

/// The signed-in user's own store, if any. Drives the "My store" entry
/// point on the marketplace tab so taps go straight to the store
/// detail screen instead of the create form when one already exists.
///
/// We call `GET /stores?user_id={me}` and then *also* filter client-side
/// — the API may or may not honor `user_id`, so the safety net keeps
/// behavior consistent regardless. Returns null when:
///   - the user is not signed in,
///   - the API returns no stores for this user.
///
/// `keepAlive` is left off so logging out/in re-runs the fetch.
final myStoreProvider = FutureProvider.autoDispose<StoreModel?>((ref) async {
  final auth = ref.watch(authStateProvider);
  final user = auth.currentUser;
  if (user == null) return null;
  final userId = user.idAsInt;
  if (userId == null) return null;

  final repo = ref.read(storeRepositoryProvider);
  final result = await repo.listStores(userId: userId, perPage: 50);
  return result.when(
    success: (paged) {
      // Defensive client-side filter — the backend may ignore `user_id`
      // and return the full catalog. Match strictly on the numeric owner.
      final mine =
          paged.data.where((s) => s.userId == userId).toList();
      if (mine.isEmpty) return null;
      return mine.first;
    },
    failure: (e) => throw e,
  );
});

// ─── My Stores (owned by user) ────────────────────────────────────────

/// Filter used by the My Stores screen chip row.
enum MyStoreFilter { all, active, pending, rejected }

final myStoreFilterProvider =
    StateProvider<MyStoreFilter>((ref) => MyStoreFilter.all);

/// All stores owned by the current user fetched via `GET /stores/my-stores`.
/// The filter chips work client-side — this provider returns the full list
/// and [filteredMyStoresProvider] applies the selected filter.
class MyStoresNotifier extends AutoDisposeAsyncNotifier<List<StoreModel>> {
  @override
  Future<List<StoreModel>> build() async {
    final repo = ref.read(storeRepositoryProvider);
    final result = await repo.listMyStores();
    return result.when(
      success: (stores) => stores,
      failure: (e) => throw e,
    );
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> deleteStore(int storeId) async {
    final repo = ref.read(storeRepositoryProvider);
    final result = await repo.deleteStore(storeId);
    result.when(
      success: (_) => ref.invalidateSelf(),
      failure: (e) => throw e,
    );
  }
}

final myStoresProvider =
    AutoDisposeAsyncNotifierProvider<MyStoresNotifier, List<StoreModel>>(
  MyStoresNotifier.new,
);

/// Client-side filtered list driven by [myStoreFilterProvider].
final filteredMyStoresProvider =
    AutoDisposeProvider<AsyncValue<List<StoreModel>>>((ref) {
  final filter = ref.watch(myStoreFilterProvider);
  final storesAsync = ref.watch(myStoresProvider);

  return storesAsync.whenData((stores) {
    switch (filter) {
      case MyStoreFilter.all:
        return stores;
      case MyStoreFilter.active:
        return stores
            .where((s) =>
                s.approvalStatus == StoreApprovalStatus.approved && s.isActive)
            .toList();
      case MyStoreFilter.pending:
        return stores
            .where(
                (s) => s.approvalStatus == StoreApprovalStatus.pending)
            .toList();
      case MyStoreFilter.rejected:
        return stores
            .where(
                (s) => s.approvalStatus == StoreApprovalStatus.rejected)
            .toList();
    }
  });
});

/// Computed summary counts for the stat cards at the top of My Stores.
class MyStoresCounts {
  final int total;
  final int active;
  final int pending;
  final int rejected;

  const MyStoresCounts({
    this.total = 0,
    this.active = 0,
    this.pending = 0,
    this.rejected = 0,
  });
}

final myStoresCountsProvider =
    AutoDisposeProvider<MyStoresCounts>((ref) {
  final stores = ref.watch(myStoresProvider).valueOrNull ?? [];
  return MyStoresCounts(
    total: stores.length,
    active: stores
        .where((s) =>
            s.approvalStatus == StoreApprovalStatus.approved && s.isActive)
        .length,
    pending: stores
        .where((s) => s.approvalStatus == StoreApprovalStatus.pending)
        .length,
    rejected: stores
        .where((s) => s.approvalStatus == StoreApprovalStatus.rejected)
        .length,
  );
});

// ─── Store products (paginated, per-store) ─────────────────────────────

class StoreProductsState {
  final List<ProductModel> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final bool isLoadingMore;

  const StoreProductsState({
    this.items = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
    this.isLoadingMore = false,
  });

  bool get hasNextPage => currentPage < lastPage;

  StoreProductsState copyWith({
    List<ProductModel>? items,
    int? currentPage,
    int? lastPage,
    int? total,
    bool? isLoadingMore,
  }) {
    return StoreProductsState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class StoreProductsNotifier
    extends AutoDisposeFamilyAsyncNotifier<StoreProductsState, int> {
  @override
  Future<StoreProductsState> build(int storeId) async {
    return _fetchPage(storeId: storeId, page: 1);
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null) return;
    if (current.isLoadingMore) return;
    if (!current.hasNextPage) return;

    state = AsyncData(current.copyWith(isLoadingMore: true));
    try {
      final next = await _fetchPage(
        storeId: arg,
        page: current.currentPage + 1,
      );
      state = AsyncData(
        StoreProductsState(
          items: [...current.items, ...next.items],
          currentPage: next.currentPage,
          lastPage: next.lastPage,
          total: next.total,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      state = AsyncData(current.copyWith(isLoadingMore: false));
    }
  }

  Future<StoreProductsState> _fetchPage({
    required int storeId,
    required int page,
  }) async {
    final repo = ref.read(storeRepositoryProvider);
    final result = await repo.listStoreProducts(
      storeId: storeId,
      page: page,
      perPage: 12,
    );
    return result.when(
      success: (paged) => StoreProductsState(
        items: paged.data,
        currentPage: paged.meta.currentPage,
        lastPage: paged.meta.lastPage,
        total: paged.meta.total,
      ),
      failure: (e) => throw e,
    );
  }
}

final storeProductsProvider = AutoDisposeAsyncNotifierProvider.family<
    StoreProductsNotifier, StoreProductsState, int>(
  StoreProductsNotifier.new,
);

// ─── Product detail ────────────────────────────────────────────────────

/// `GET /products/{slug}` — used by the product detail screen.
final productDetailProvider =
    AutoDisposeFutureProvider.family<ProductModel, String>((ref, slug) async {
  final repo = ref.watch(storeRepositoryProvider);
  final result = await repo.showProduct(slug);
  return result.when(
    success: (data) => data,
    failure: (e) => throw e,
  );
});

// ─── Create store ──────────────────────────────────────────────────────

class CreateStoreInput {
  final String nameAr;
  final String nameEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final StoreType storeType;
  final int? governorateId;
  final String? phone;
  final String? whatsapp;
  final String? logoPath;
  final String? coverImagePath;

  const CreateStoreInput({
    required this.nameAr,
    required this.nameEn,
    this.descriptionAr,
    this.descriptionEn,
    required this.storeType,
    this.governorateId,
    this.phone,
    this.whatsapp,
    this.logoPath,
    this.coverImagePath,
  });
}

class CreateStoreNotifier extends AutoDisposeAsyncNotifier<StoreModel?> {
  @override
  Future<StoreModel?> build() async => null;

  Future<StoreModel> submit(CreateStoreInput input) async {
    state = const AsyncLoading();
    final repo = ref.read(storeRepositoryProvider);
    final result = await repo.createStore(
      nameAr: input.nameAr,
      nameEn: input.nameEn,
      descriptionAr: input.descriptionAr,
      descriptionEn: input.descriptionEn,
      storeType: input.storeType,
      governorateId: input.governorateId,
      phone: input.phone,
      whatsapp: input.whatsapp,
      logoPath: input.logoPath,
      coverImagePath: input.coverImagePath,
    );
    return result.when(
      success: (store) {
        state = AsyncData(store);
        // The new store should appear on the next stores-list refresh
        // and the marketplace "My store" button should jump straight
        // to the new store on the next tap.
        ref.invalidate(storeListProvider);
        ref.invalidate(myStoreProvider);
        return store;
      },
      failure: (e) {
        state = AsyncError(e, StackTrace.current);
        throw e;
      },
    );
  }
}

final createStoreProvider =
    AutoDisposeAsyncNotifierProvider<CreateStoreNotifier, StoreModel?>(
  CreateStoreNotifier.new,
);

// ─── Update store ─────────────────────────────────────────────────────

class UpdateStoreInput {
  final int id;
  final String? nameAr;
  final String? nameEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final StoreType? storeType;
  final int? governorateId;
  final String? phone;
  final String? whatsapp;
  final String? logoPath;
  final String? coverImagePath;

  const UpdateStoreInput({
    required this.id,
    this.nameAr,
    this.nameEn,
    this.descriptionAr,
    this.descriptionEn,
    this.storeType,
    this.governorateId,
    this.phone,
    this.whatsapp,
    this.logoPath,
    this.coverImagePath,
  });
}

class UpdateStoreNotifier extends AutoDisposeAsyncNotifier<StoreModel?> {
  @override
  Future<StoreModel?> build() async => null;

  Future<StoreModel> submit(UpdateStoreInput input) async {
    state = const AsyncLoading();
    final repo = ref.read(storeRepositoryProvider);
    final result = await repo.updateStore(
      id: input.id,
      nameAr: input.nameAr,
      nameEn: input.nameEn,
      descriptionAr: input.descriptionAr,
      descriptionEn: input.descriptionEn,
      storeType: input.storeType,
      governorateId: input.governorateId,
      phone: input.phone,
      whatsapp: input.whatsapp,
      logoPath: input.logoPath,
      coverImagePath: input.coverImagePath,
    );
    return result.when(
      success: (store) {
        state = AsyncData(store);
        ref.invalidate(storeListProvider);
        ref.invalidate(myStoreProvider);
        ref.invalidate(myStoresProvider);
        return store;
      },
      failure: (e) {
        state = AsyncError(e, StackTrace.current);
        throw e;
      },
    );
  }
}

final updateStoreProvider =
    AutoDisposeAsyncNotifierProvider<UpdateStoreNotifier, StoreModel?>(
  UpdateStoreNotifier.new,
);

// ─── Create product ────────────────────────────────────────────────────

class CreateProductInput {
  final int storeId;
  final String nameAr;
  final String nameEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final double? price;
  final int? categoryId;
  final List<String> imagePaths;

  const CreateProductInput({
    required this.storeId,
    required this.nameAr,
    required this.nameEn,
    this.descriptionAr,
    this.descriptionEn,
    this.price,
    this.categoryId,
    this.imagePaths = const [],
  });
}

class CreateProductNotifier extends AutoDisposeAsyncNotifier<ProductModel?> {
  @override
  Future<ProductModel?> build() async => null;

  Future<ProductModel> submit(CreateProductInput input) async {
    state = const AsyncLoading();
    final repo = ref.read(storeRepositoryProvider);
    final result = await repo.createProduct(
      storeId: input.storeId,
      nameAr: input.nameAr,
      nameEn: input.nameEn,
      descriptionAr: input.descriptionAr,
      descriptionEn: input.descriptionEn,
      price: input.price,
      categoryId: input.categoryId,
      imagePaths: input.imagePaths,
    );
    return result.when(
      success: (product) {
        state = AsyncData(product);
        ref.invalidate(storeProductsProvider(input.storeId));
        return product;
      },
      failure: (e) {
        state = AsyncError(e, StackTrace.current);
        throw e;
      },
    );
  }
}

final createProductProvider =
    AutoDisposeAsyncNotifierProvider<CreateProductNotifier, ProductModel?>(
  CreateProductNotifier.new,
);
